-- Refund sync: record a refund, its items and the restocked units in one
-- all-or-nothing step.
--
-- Run once in the Supabase SQL editor, after 20261208_refunds.sql.
-- Safe to run again ("create or replace"). Runs in one transaction: if any
-- line fails, nothing is applied.
--
-- 1. apply_stock_delta_internal: same definition as on the server today,
--    except the reason list now also allows 'refund'. adjust_stock (the
--    function the app calls for stock changes) is NOT changed, so the app
--    cannot add stock with reason 'refund' directly; only
--    create_sale_refund can, and only for items of a real refund.
-- 2. create_sale_refund(p_refund, p_items): called by the app's sync.

begin;

-- ── 1. Allow the 'refund' stock reason ────────────────────────────────────
create or replace function public.apply_stock_delta_internal(p_product_id uuid, p_inventory_id uuid, p_delta integer, p_operation_id uuid, p_reason text)
 returns void
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_business uuid;
  v_current integer;
  v_new integer;
  v_clamp boolean := p_reason in ('sale', 'legacy');
begin
  if p_reason not in ('sale','legacy','adjustment','initial','refund') then
    raise exception 'Unknown stock reason: %', p_reason;
  end if;

  -- Idempotency: serialize retries of the same operation, then no-op if applied
  if p_operation_id is not null then
    perform pg_advisory_xact_lock(hashtextextended(p_operation_id::text, 0));
    if exists (select 1 from applied_stock_operations
               where operation_id = p_operation_id) then
      return;
    end if;
  end if;

  select i.business_id into v_business
  from inventories i
  join products p on p.business_id = i.business_id
  where i.id = p_inventory_id and p.id = p_product_id;
  if v_business is null then
    raise exception 'Product and inventory do not belong to the same business';
  end if;

  -- Make sure a stock row exists (prices copied from the catalog product)
  insert into inventory_stock
    (product_id, inventory_id, quantity, sell_price_usd, cost_price_usd, low_stock_threshold)
  select id, p_inventory_id, 0, sell_price_usd, cost_price_usd, low_stock_threshold
  from products where id = p_product_id
  on conflict (product_id, inventory_id) do nothing;

  select quantity into v_current from inventory_stock
  where product_id = p_product_id and inventory_id = p_inventory_id
  for update;

  v_new := v_current + p_delta;

  if v_new < 0 then
    if v_clamp then
      -- Sales never fail: clamp to 0 and record the mismatch
      insert into stock_discrepancies
        (business_id, inventory_id, product_id, operation_id,
         expected_delta, applied_delta, shortfall)
      values (v_business, p_inventory_id, p_product_id, p_operation_id,
              p_delta, -v_current, -v_new);
      v_new := 0;
    else
      raise exception 'Insufficient stock: have %, need %', v_current, -p_delta;
    end if;
  end if;

  update inventory_stock
  set quantity = v_new, updated_at = now()
  where product_id = p_product_id and inventory_id = p_inventory_id;

  -- TRANSITION MIRROR (remove when products.quantity is dropped):
  -- keep the old column correct for the old app, Main inventory only
  if p_inventory_id = default_inventory_id(v_business) then
    update products set quantity = v_new, updated_at = now()
    where id = p_product_id;
  end if;

  if p_operation_id is not null then
    insert into applied_stock_operations (operation_id, product_id, delta, inventory_id)
    values (p_operation_id, p_product_id, p_delta, p_inventory_id);
  end if;
end $function$;

-- ── 2. Record a refund ────────────────────────────────────────────────────
-- p_refund: {id, business_id, sale_id, exchange_rate_used, refund_method,
--            cash_usd, cash_lbp, reason, return_period_overridden, created_at}
-- p_items:  [{id, sale_item_id, product_id, product_name_snapshot, quantity,
--             cost_price_usd_snapshot, restocked}]
-- Prices and the total come from the sale on the server, not from the app.
-- Sending the same refund again does nothing (safe retries).
create or replace function public.create_sale_refund(p_refund jsonb, p_items jsonb)
 returns void
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_refund_id uuid := (p_refund ->> 'id')::uuid;
  v_sale_id uuid := (p_refund ->> 'sale_id')::uuid;
  v_business uuid;
  v_inventory uuid;
  v_total numeric;
  v_item jsonb;
  v_product uuid;
  v_unit numeric;
  v_qty integer;
  v_restock boolean;
begin
  select business_id, inventory_id into v_business, v_inventory
    from sales where id = v_sale_id;
  if v_business is null then
    raise exception 'Sale not found for refund' using errcode = 'P0001';
  end if;
  v_inventory := coalesce(v_inventory, default_inventory_id(v_business));

  if not (is_business_owner(v_business)
          or (has_permission(v_business, 'process_refunds')
              and has_inventory_access(v_inventory, 'pos'))) then
    raise exception 'Not allowed to refund this sale' using errcode = '42501';
  end if;

  select coalesce(sum(round(si.unit_price_usd * (e ->> 'quantity')::integer, 2)), 0)
    into v_total
    from jsonb_array_elements(p_items) e
    join sale_items si on si.id = (e ->> 'sale_item_id')::uuid;

  insert into sale_refunds
    (id, business_id, sale_id, total_usd, exchange_rate_used, refund_method,
     cash_usd, cash_lbp, reason, return_period_overridden, created_at)
  values
    (v_refund_id,
     (p_refund ->> 'business_id')::uuid,
     v_sale_id,
     v_total,
     (p_refund ->> 'exchange_rate_used')::numeric,
     p_refund ->> 'refund_method',
     coalesce((p_refund ->> 'cash_usd')::numeric, 0),
     coalesce((p_refund ->> 'cash_lbp')::numeric, 0),
     p_refund ->> 'reason',
     coalesce((p_refund ->> 'return_period_overridden')::boolean, false),
     coalesce((p_refund ->> 'created_at')::timestamptz, now()))
  on conflict (id) do nothing;
  if not found then
    return; -- already recorded: a retry
  end if;

  for v_item in select * from jsonb_array_elements(p_items) loop
    v_product := (v_item ->> 'product_id')::uuid;
    v_qty := (v_item ->> 'quantity')::integer;
    select unit_price_usd into v_unit
      from sale_items where id = (v_item ->> 'sale_item_id')::uuid;
    v_restock := coalesce((v_item ->> 'restocked')::boolean, true)
      and v_product is not null
      and exists (select 1 from products where id = v_product);

    -- The insert trigger checks the item belongs to the sale and that no
    -- more is refunded than was sold, and fills a missing cost snapshot.
    insert into sale_refund_items
      (id, refund_id, sale_item_id, product_id, product_name_snapshot,
       quantity, unit_price_usd, subtotal_usd, cost_price_usd_snapshot,
       restocked)
    values
      ((v_item ->> 'id')::uuid,
       v_refund_id,
       (v_item ->> 'sale_item_id')::uuid,
       v_product,
       v_item ->> 'product_name_snapshot',
       v_qty,
       coalesce(v_unit, 0),
       round(coalesce(v_unit, 0) * v_qty, 2),
       (v_item ->> 'cost_price_usd_snapshot')::numeric,
       v_restock);

    if v_restock then
      -- The refund item id is the idempotency key for the stock change.
      perform apply_stock_delta_internal(
        v_product, v_inventory, v_qty, (v_item ->> 'id')::uuid, 'refund');
    end if;
  end loop;
end $function$;

revoke all on function public.create_sale_refund(jsonb, jsonb) from public, anon;
grant execute on function public.create_sale_refund(jsonb, jsonb) to authenticated;

commit;

-- ── Checks (read-only; run one at a time) ──────────────────────────────────
-- 1. 'refund' is now an allowed stock reason (expect: true):
-- select pg_get_functiondef('public.apply_stock_delta_internal'::regproc)
--   like '%''initial'',''refund''%';
--
-- 2. create_sale_refund exists and only signed-in users can run it
--    (expect: authenticated = true, anon = false):
-- select has_function_privilege('authenticated',
--          'public.create_sale_refund(jsonb, jsonb)', 'execute') as authenticated,
--        has_function_privilege('anon',
--          'public.create_sale_refund(jsonb, jsonb)', 'execute') as anon;

-- ── Rollback ───────────────────────────────────────────────────────────────
-- Re-create apply_stock_delta_internal exactly as in section 1 but with the
-- original reason list:
--   if p_reason not in ('sale','legacy','adjustment','initial') then
-- and then:
-- drop function if exists public.create_sale_refund(jsonb, jsonb);
