"""
WebSocket routes for real-time POS, KDS, Waiter, and Customer QR updates.
"""
from fastapi import APIRouter, WebSocket, WebSocketDisconnect, Query
from typing import Optional
from dependencies_tenant import decode_token
from utils.ws_manager import ws_manager

router = APIRouter(tags=["Restaurant WebSockets"])


@router.websocket("/ws/restaurant/{outlet_id}")
async def restaurant_outlet_ws(
    websocket: WebSocket,
    outlet_id: str,
    token: Optional[str] = Query(None),
):
    """
    Real-time channel for POS Counter, KDS, Waiter Panel, and Admin.
    Requires a valid JWT token in `?token=...` query parameter.
    """
    if not token:
        await websocket.close(code=1008, reason="Missing token")
        return

    payload = decode_token(token)
    if not payload or not payload.get("tenant_id"):
        await websocket.close(code=1008, reason="Invalid token or missing tenant_id")
        return

    tenant_id = str(payload["tenant_id"])
    await ws_manager.connect_outlet(websocket, tenant_id, outlet_id)
    try:
        while True:
            data = await websocket.receive_text()
            if data == "ping":
                await websocket.send_text("pong")
    except WebSocketDisconnect:
        ws_manager.disconnect_outlet(websocket, tenant_id, outlet_id)
    except Exception:
        ws_manager.disconnect_outlet(websocket, tenant_id, outlet_id)


@router.websocket("/ws/customer/orders/{order_id}")
async def customer_order_ws(
    websocket: WebSocket,
    order_id: str,
):
    """
    Public real-time channel for Customer QR order status tracking.
    """
    await ws_manager.connect_order(websocket, order_id)
    try:
        while True:
            data = await websocket.receive_text()
            if data == "ping":
                await websocket.send_text("pong")
    except WebSocketDisconnect:
        ws_manager.disconnect_order(websocket, order_id)
    except Exception:
        ws_manager.disconnect_order(websocket, order_id)
