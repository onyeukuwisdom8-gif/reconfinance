/*
# Fresh Launch Data Reset

## Purpose
Clears all user/account data and activity logs to prepare the Medacin platform
for a fresh launch. No tables, columns, constraints, RLS policies, or schema
objects are modified or dropped.

## What Gets Cleared
- All user-facing data tables: portfolios, positions, orders, wallets,
  wallet_transactions, deposit_requests, withdrawal_requests,
  balance_adjustments, activity_logs, notifications, admin_notifications,
  messages, watchlist_items, trading_settings, wallet_settings,
  crypto_wallets, account_locks, withdrawal_locks, rate_limits
- All auth.users records (deleted via cascade-safe approach)

## What Is Preserved
- All table schemas, columns, relationships, RLS policies
- market_instruments (21 rows of reference data)
- admin_settings (4 rows of Telegram/WhatsApp config)
- All API keys, environment variables, Supabase config, storage config
- All edge functions and application code

## Security
- No schema or policy changes
- Uses TRUNCATE with RESTART IDENTITY for clean slate
- auth.users deleted separately to avoid cascade issues
*/

-- Clear all user data tables (order respects foreign key relationships)
TRUNCATE TABLE 
  public.activity_logs,
  public.admin_notifications,
  public.notifications,
  public.messages,
  public.balance_adjustments,
  public.wallet_transactions,
  public.deposit_requests,
  public.withdrawal_requests,
  public.orders,
  public.positions,
  public.watchlist_items,
  public.portfolio_holdings,
  public.price_alerts,
  public.trading_settings,
  public.wallet_settings,
  public.crypto_balances,
  public.crypto_wallets,
  public.deposit_accounts,
  public.account_locks,
  public.withdrawal_locks,
  public.rate_limits,
  public.portfolios,
  public.wallets
RESTART IDENTITY CASCADE;

-- Delete all auth users (profiles cascade-deleted via FK or truncated above)
DELETE FROM auth.users;
