-- Cash received in USD / LBP, change given, and cash + card split sales.
--
-- Run once in the Supabase SQL editor BEFORE installing an app version that
-- sends these columns. Safe to run again: every statement is
-- "if not exists" / "drop ... if exists" first. Everything runs in one
-- transaction: if any line fails, nothing is applied.
--
-- No RLS change: these are new columns on tables that already have policies.

begin;

-- ── Sales: how the sale was paid ───────────────────────────────────────────
-- All nullable: old rows and older app versions leave them empty.
--   card_usd           card part in USD (card sale = total, split = card part)
--   cash_received_*    notes the customer handed over, per currency
--   change_*           money given back, per currency
-- Cash kept in the drawer per currency = received - change.
alter table sales add column if not exists card_usd numeric;
alter table sales add column if not exists cash_received_usd numeric;
alter table sales add column if not exists cash_received_lbp numeric;
alter table sales add column if not exists change_usd numeric;
alter table sales add column if not exists change_lbp numeric;

alter table sales drop constraint if exists sales_payment_amounts_check;
alter table sales add constraint sales_payment_amounts_check check (
  coalesce(card_usd, 0) >= 0 and
  coalesce(cash_received_usd, 0) >= 0 and
  coalesce(cash_received_lbp, 0) >= 0 and
  coalesce(change_usd, 0) >= 0 and
  coalesce(change_lbp, 0) >= 0
);

-- Allow the new 'split' payment type (cash + card). The name of the existing
-- check on payment_type is not recorded in this repo, so drop any check that
-- mentions it, then add a named one. NOT VALID: old rows with unexpected
-- values don't block the migration; new and updated rows are checked.
do $$
declare
  c record;
begin
  for c in
    select conname from pg_constraint
    where conrelid = 'public.sales'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%payment_type%'
  loop
    execute format('alter table public.sales drop constraint %I', c.conname);
  end loop;
end $$;

alter table sales add constraint sales_payment_type_check
  check (payment_type in ('cash', 'card', 'credit', 'split')) not valid;

-- ── Businesses: LBP change rounding ────────────────────────────────────────
-- Step that LBP change is rounded down to. 1 = no rounding (whole pound),
-- the default until the owner picks another value in Settings.
alter table businesses add column if not exists lbp_change_rounding integer
  not null default 1;
alter table businesses drop constraint if exists
  businesses_lbp_change_rounding_check;
alter table businesses add constraint businesses_lbp_change_rounding_check
  check (lbp_change_rounding in (1, 1000, 5000, 10000));

commit;
