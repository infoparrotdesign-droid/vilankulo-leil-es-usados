-- Isolated PostgreSQL fixture for the current buyer-side commission policy.
create role anon;
create role authenticated;
create schema auth;
create or replace function auth.uid()
returns uuid language sql stable
as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;

create table public.marketplace_sales (
  id uuid primary key,
  buyer_id uuid not null,
  agreed_price numeric(12,2) not null
);

create table public.marketplace_sale_financials (
  sale_id uuid primary key references public.marketplace_sales(id),
  commission_rate numeric(5,4) not null,
  commission_amount numeric(12,2) not null,
  buyer_total_amount numeric(12,2) not null,
  seller_net_amount numeric(12,2) not null
);
