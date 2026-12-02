create extension if not exists pgcrypto;

create table if not exists public.businesses (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  owner_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);

create table if not exists public.business_members (
  business_id uuid not null references public.businesses(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'staff' check (role in ('owner','admin','manager','operator','fulfilment','viewer')),
  created_at timestamptz not null default now(),
  primary key (business_id,user_id)
);

create or replace function public.is_business_member(target_business uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.business_members m where m.business_id=target_business and m.user_id=auth.uid()); $$;

create or replace function public.is_business_admin(target_business uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.business_members m where m.business_id=target_business and m.user_id=auth.uid() and m.role in ('owner','admin')); $$;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name text not null,
  sku text,
  description text,
  material text,
  colour text,
  price numeric(12,2) not null default 0 check (price >= 0),
  status text not null default 'draft' check (status in ('draft','active','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index if not exists products_business_sku_unique on public.products(business_id,sku) where sku is not null;

create table if not exists public.product_files (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  storage_path text not null,
  original_name text not null,
  file_type text not null,
  file_size bigint not null check (file_size >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name text not null,
  email text,
  phone text,
  created_at timestamptz not null default now()
);
create index if not exists customers_business_email_idx on public.customers(business_id,email);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  customer_id uuid references public.customers(id) on delete set null,
  external_order_id text,
  source text not null default 'manual',
  order_number text not null,
  status text not null default 'new',
  currency char(3) not null default 'CAD',
  subtotal numeric(12,2) not null default 0,
  tax numeric(12,2) not null default 0,
  shipping numeric(12,2) not null default 0,
  total numeric(12,2) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (business_id,order_number)
);
create unique index if not exists orders_external_unique on public.orders(business_id,source,external_order_id) where external_order_id is not null;

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(12,2) not null default 0,
  model_storage_path text,
  created_at timestamptz not null default now()
);

create table if not exists public.printers (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name text not null,
  brand text not null,
  model text not null,
  connection_type text not null default 'lan',
  capabilities jsonb not null default '{}'::jsonb,
  status text not null default 'unregistered',
  created_at timestamptz not null default now()
);

create table if not exists public.production_jobs (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  order_item_id uuid references public.order_items(id) on delete set null,
  printer_id uuid references public.printers(id) on delete set null,
  status text not null default 'queued',
  progress numeric(5,2) not null default 0 check (progress between 0 and 100),
  job_file_path text,
  error_message text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.materials (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name text not null,
  material_type text not null,
  colour text,
  grams_on_hand integer not null default 0 check (grams_on_hand >= 0),
  low_stock_grams integer not null default 250 check (low_stock_grams >= 0),
  cost_per_kg numeric(12,2) not null default 0 check (cost_per_kg >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.shipments (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  order_id uuid not null references public.orders(id) on delete cascade,
  carrier text,
  tracking_number text,
  status text not null default 'awaiting_quality_check',
  label_storage_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.store_connections (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  provider text not null check (provider in ('shopify','woocommerce','custom')),
  store_url text not null,
  external_store_id text,
  credential_reference text,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create or replace function public.add_business_owner_membership()
returns trigger language plpgsql security definer set search_path=public
as $ begin
  insert into public.business_members(business_id,user_id,role) values(new.id,new.owner_id,'owner');
  return new;
end; $;
drop trigger if exists business_owner_membership on public.businesses;
create trigger business_owner_membership after insert on public.businesses
for each row execute function public.add_business_owner_membership();

alter table public.businesses enable row level security;
alter table public.business_members enable row level security;
create policy businesses_select_members on public.businesses for select using (public.is_business_member(id) or owner_id=auth.uid());
create policy businesses_insert_owner on public.businesses for insert with check (owner_id=auth.uid());
create policy businesses_update_admin on public.businesses for update using (public.is_business_admin(id)) with check (public.is_business_admin(id));
create policy members_select_same_business on public.business_members for select using (public.is_business_member(business_id) or user_id=auth.uid());
create policy members_manage_admin on public.business_members for all using (public.is_business_admin(business_id)) with check (public.is_business_admin(business_id));

do $$
declare table_name text;
begin
  foreach table_name in array array['products','product_files','customers','orders','order_items','printers','production_jobs','materials','shipments','store_connections']
  loop
    execute format('alter table public.%I enable row level security',table_name);
    execute format('create policy tenant_isolation on public.%I for all using (public.is_business_member(business_id)) with check (public.is_business_member(business_id))',table_name);
  end loop;
end $$;
