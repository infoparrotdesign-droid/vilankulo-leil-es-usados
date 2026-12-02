-- Sale insertion records the private commission, adds it to buyer total, and preserves seller base.
begin;
insert into public.marketplace_sales (id,buyer_id,agreed_price)
values ('11111111-1111-4111-8111-111111111111','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',1000.00);

do $$
declare financial_row public.marketplace_sale_financials;
begin
  select * into financial_row from public.marketplace_sale_financials
  where sale_id='11111111-1111-4111-8111-111111111111';
  if not found then raise exception 'FAIL: trigger did not create private financial row'; end if;
  if financial_row.commission_rate<>0.1000
     or financial_row.commission_amount<>100.00
     or financial_row.buyer_total_amount<>1100.00
     or financial_row.seller_net_amount<>1000.00 then
    raise exception 'FAIL: unexpected financial values: %',row_to_json(financial_row);
  end if;
  if (select count(*) from public.marketplace_sales)<>1
     or (select count(*) from public.marketplace_sale_financials)<>1 then
    raise exception 'FAIL: unexpected fixture row counts';
  end if;
end $$;

insert into public.marketplace_sales(id,buyer_id,agreed_price)
values ('22222222-2222-4222-8222-222222222222','bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',1250.50);

do $$
begin
  if not exists (
    select 1 from public.marketplace_sale_financials
    where sale_id='22222222-2222-4222-8222-222222222222'
      and commission_amount=125.05
      and buyer_total_amount=1375.55
      and seller_net_amount=1250.50
  ) then raise exception 'FAIL: second sale financial record is incorrect'; end if;
end $$;

select set_config('request.jwt.claim.sub','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',false);
do $$
begin
  if not exists (
    select 1 from public.get_my_buyer_sale_totals()
    where sale_id='11111111-1111-4111-8111-111111111111'
      and buyer_total_amount=1100.00
  ) then raise exception 'FAIL: buyer cannot read only their final payable total'; end if;
  if exists (
    select 1 from public.get_my_buyer_sale_totals()
    where sale_id='22222222-2222-4222-8222-222222222222'
  ) then raise exception 'FAIL: buyer can read another buyer total'; end if;
end $$;
rollback;
