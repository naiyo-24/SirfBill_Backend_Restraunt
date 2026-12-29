"""
Thread-safe / async WebSocket ConnectionManager for real-time restaurant updates.

Supports:
- Outlet rooms keyed by (tenant_id, outlet_id) for POS, KDS, Waiter, and Admin terminals.
- Order rooms keyed by order_id for unauthenticated Customer QR order tracking.
"""
import asyncio
import json
from datetime import datetime, timezone
from typing import Dict, Set, Tuple, Optional, Any
from fastapi import WebSocket


class ConnectionManager:
    """Manages active WebSocket connections per (tenant_id, outlet_id) and per order_id."""

    def __init__(self):
        self.outlet_connections: Dict[Tuple[str, str], Set[WebSocket]] = {}
        self.order_connections: Dict[str, Set[WebSocket]] = {}
        self._loop: Optional[asyncio.AbstractEventLoop] = None

    def set_loop(self, loop: asyncio.AbstractEventLoop) -> None:
        self._loop = loop

    async def connect_outlet(self, websocket: WebSocket, tenant_id: str, outlet_id: str) -> None:
        await websocket.accept()
        if self._loop is None:
            self._loop = asyncio.get_running_loop()
        key = (str(tenant_id), str(outlet_id))
        self.outlet_connections.setdefault(key, set()).add(websocket)
        print(f"🔌 [WS CONNECT] tenant={tenant_id} outlet={outlet_id} total={len(self.outlet_connections[key])}")

    def disconnect_outlet(self, websocket: WebSocket, tenant_id: str, outlet_id: str) -> None:
        key = (str(tenant_id), str(outlet_id))
        conns = self.outlet_connections.get(key)
        if conns:
            conns.discard(websocket)
            if not conns:
                self.outlet_connections.pop(key, None)

    async def connect_order(self, websocket: WebSocket, order_id: str) -> None:
        await websocket.accept()
        if self._loop is None:
            self._loop = asyncio.get_running_loop()
        key = str(order_id)
        self.order_connections.setdefault(key, set()).add(websocket)

    def disconnect_order(self, websocket: WebSocket, order_id: str) -> None:
        key = str(order_id)
        conns = self.order_connections.get(key)
        if conns:
            conns.discard(websocket)
            if not conns:
                self.order_connections.pop(key, None)

    async def _send_to_set(self, sockets: Set[WebSocket], message: str) -> Set[WebSocket]:
        targets = list(sockets)
        if not targets:
            return set()
        results = await asyncio.gather(
            *(ws.send_text(message) for ws in targets),
            return_exceptions=True,
        )
        return {ws for ws, res in zip(targets, results) if isinstance(res, Exception)}

    async def broadcast_to_outlet(self, tenant_id: str, outlet_id: str, payload: dict) -> None:
        key = (str(tenant_id), str(outlet_id))
        sockets = self.outlet_connections.get(key)
        if not sockets:
            return
        message = json.dumps(payload, default=str)
        dead = await self._send_to_set(sockets, message)
        for ws in dead:
            sockets.discard(ws)

    async def broadcast_to_order(self, order_id: str, payload: dict) -> None:
        key = str(order_id)
        sockets = self.order_connections.get(key)
        if not sockets:
            return
        message = json.dumps(payload, default=str)
        dead = await self._send_to_set(sockets, message)
        for ws in dead:
            sockets.discard(ws)

    def broadcast_sync(
        self,
        event: str,
        tenant_id: Optional[Any] = None,
        outlet_id: Optional[Any] = None,
        order_id: Optional[Any] = None,
        status: Optional[str] = None,
        extra: Optional[dict] = None,
    ) -> None:
        """
        Schedule a broadcast from synchronous FastAPI route handlers.
        Safe no-op if no event loop or no active listeners.
        """
        if self._loop is None or self._loop.is_closed():
            return

        payload = {
            "event": event,
            "tenant_id": str(tenant_id) if tenant_id else None,
            "outlet_id": str(outlet_id) if outlet_id else None,
            "order_id": str(order_id) if order_id else None,
            "status": status,
            "timestamp": datetime.now(timezone.utc).isoformat(),
        }
        if extra:
            payload.update(extra)

        if tenant_id and outlet_id and (str(tenant_id), str(outlet_id)) in self.outlet_connections:
            print(f"📡 [WS BROADCAST] {event} -> tenant={tenant_id} outlet={outlet_id}")
            asyncio.run_coroutine_threadsafe(
                self.broadcast_to_outlet(str(tenant_id), str(outlet_id), payload),
                self._loop,
            )

        if order_id and str(order_id) in self.order_connections:
            asyncio.run_coroutine_threadsafe(
                self.broadcast_to_order(str(order_id), payload),
                self._loop,
            )


ws_manager = ConnectionManager()
