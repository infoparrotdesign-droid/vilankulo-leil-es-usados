-- VilaShop business rule: seller keeps the agreed base price.
-- The platform adds 10% to the buyer-facing total without exposing a commission line to buyers.
create or replace function public.capture_marketplace_sale_financials()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  applied_commission_rate numeric(5,4) := 0.1000;
  calculated_commission numeric(12,2);
begin
  calculated_commission := round(new.agreed_price * applied_commission_rate, 2);

  insert into public.marketplace_sale_financials
    (sale_id, commission_rate, commission_amount, buyer_total_amount, seller_net_amount)
  values (
    new.id,
    applied_commission_rate,
    calculated_commission,
    new.agreed_price + calculated_commission,
    new.agreed_price
  );

  return new;
end;
$$;

revoke all on function public.capture_marketplace_sale_financials() from public, anon, authenticated;
drop trigger if exists marketplace_sales_capture_financials on public.marketplace_sales;
create trigger marketplace_sales_capture_financials
  after insert on public.marketplace_sales
  for each row
  execute function public.capture_marketplace_sale_financials();

-- Buyers can read only their final payable amount, never the commission breakdown.
create or replace function public.get_my_buyer_sale_totals()
returns table (sale_id uuid, buyer_total_amount numeric(12,2))
language sql
stable
security definer
set search_path = ''
as $$
  select s.id, f.buyer_total_amount
  from public.marketplace_sales s
  join public.marketplace_sale_financials f on f.sale_id = s.id
  where s.buyer_id = (select auth.uid());
$$;

revoke all on function public.get_my_buyer_sale_totals() from public, anon;
grant execute on function public.get_my_buyer_sale_totals() to authenticated;
