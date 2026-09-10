/*
# Update Admin Email for Fresh Launch

## Purpose
Changes the auto-admin trigger so that the FIRST user who registers with
`onyeukuwisdom@gmail.com` is automatically assigned both `is_admin = true`
AND `role = 'ADMIN'`. The previous designated email (`onyuku.com@gmail.com`)
is removed. All other registrations receive `is_admin = false` and
`role = 'USER'` as before.

## Changes
1. Replaces the `handle_new_user()` SECURITY DEFINER trigger function:
   - Sets `is_admin = true` AND `role = 'ADMIN'` when email matches
     `onyeukuwisdom@gmail.com`
   - Sets `is_admin = false` AND `role = 'USER'` for all other emails
   - Still creates the portfolio row (cash_balance = 0, starting_balance = 0)
2. No schema changes — only the function body changes.

## Security
- The `is_admin` flag and `role` column are set server-side in a SECURITY
  DEFINER trigger — users cannot set these themselves via the API.
- Only the specific email address receives admin privileges.
- Supabase prevents duplicate email registrations, so only one account with
  `onyeukuwisdom@gmail.com` can ever exist — the "first user" condition is
  naturally enforced.
- The trigger function remains SECURITY DEFINER with search_path = 'public'.
*/

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
BEGIN
  INSERT INTO public.profiles (id, first_name, last_name, username, phone, country, referral_code, is_admin, role)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'first_name', ''),
    COALESCE(NEW.raw_user_meta_data->>'last_name', ''),
    NEW.raw_user_meta_data->>'username',
    NEW.raw_user_meta_data->>'phone',
    NEW.raw_user_meta_data->>'country',
    NEW.raw_user_meta_data->>'referral_code',
    (NEW.email = 'onyeukuwisdom@gmail.com'),
    CASE WHEN NEW.email = 'onyeukuwisdom@gmail.com' THEN 'ADMIN' ELSE 'USER' END
  )
  ON CONFLICT (id) DO UPDATE SET
    is_admin = EXCLUDED.is_admin,
    role = EXCLUDED.role;

  INSERT INTO public.portfolios (user_id, cash_balance, starting_balance)
  VALUES (NEW.id, 0, 0)
  ON CONFLICT DO NOTHING;

  RETURN NEW;
END;
$function$;
