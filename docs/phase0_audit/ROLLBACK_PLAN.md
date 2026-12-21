# Rollback Plan

## 1. Pre-Cutover Guarantee
- **Zero destructive changes** are made to `sirfbill_restraunt` during Phases 1–9.
- A verified `pg_dump` backup of `sirfbill_restraunt` is taken before Phase 6.

## 2. Instant Rollback Procedure (If Cutover Fails)
1. **Revert Routing**: Set `MULTI_TENANT_MODE=false` (or revert `get_db` dependency) so all traffic routes back to the original `sirfbill_restraunt` database.
2. **Restore Backup (if needed)**:
   ```bash
   pg_restore -U postgres -d sirfbill_restraunt --clean --if-exists sirfbill_restraunt_backup.dump
   ```
3. **Verify**: Run smoke tests on `/api/auth/admin-login`, `/api/restaurant/orders`, and `/api/subscriptions/plans`.
4. **Keep `sirfbill_master` & `sirfbill_t001` intact** for post-mortem debugging without impacting live operations.
