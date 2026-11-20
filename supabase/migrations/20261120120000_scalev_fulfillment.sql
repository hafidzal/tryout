-- Store the minimum order data needed for fulfillment; the browser cannot read or write it.
create table public.scalev_orders (
  order_id text primary key,
  buyer_email text,
  buyer_name text,
  variant_id text,
  order_received boolean not null default false,
  paid boolean not null default false,
  activated_at timestamptz,
  next_attempt_at timestamptz not null default now(),
  attempts integer not null default 0,
  last_error text
);

create table public.scalev_events (
  event_id text primary key,
  order_id text not null,
  event_type text not null,
  received_at timestamptz not null default now()
);

alter table public.scalev_orders enable row level security;
alter table public.scalev_events enable row level security;
revoke all on public.scalev_orders, public.scalev_events from public, anon, authenticated;
grant select, insert, update on public.scalev_orders to service_role;
grant select, insert on public.scalev_events to service_role;

create index scalev_orders_fulfillment_idx on public.scalev_orders (next_attempt_at)
where order_received and paid and activated_at is null;

create function public.record_scalev_event(
  event_key text, kind text, order_key text, email_address text, customer_name text, purchased_variant text
)
returns void
language plpgsql
set search_path = ''
as $$
begin
  insert into public.scalev_events (event_id, order_id, event_type)
  values (event_key, order_key, kind)
  on conflict (event_id) do nothing;
  if not found then
    return;
  end if;

  if kind = 'order.created' then
    insert into public.scalev_orders (order_id, buyer_email, buyer_name, variant_id, order_received)
    values (order_key, email_address, customer_name, purchased_variant, true)
    on conflict (order_id) do update
    set buyer_email = excluded.buyer_email, buyer_name = excluded.buyer_name,
        variant_id = excluded.variant_id, order_received = true
    where not scalev_orders.order_received;
  elsif kind = 'payment.received' then
    insert into public.scalev_orders (order_id, paid)
    values (order_key, true)
    on conflict (order_id) do update set paid = true;
  end if;
end;
$$;

create function public.claim_scalev_order(expected_variant text)
returns table (order_id text, buyer_email text, buyer_name text, attempts integer)
language sql
set search_path = ''
as $$
  update public.scalev_orders as target
  set next_attempt_at = now() + interval '2 minutes',
      attempts = target.attempts + 1
  where target.order_id = (
    select candidate.order_id
    from public.scalev_orders as candidate
    where candidate.order_received and candidate.paid and candidate.activated_at is null
      and candidate.buyer_email is not null and candidate.variant_id = expected_variant
      and candidate.next_attempt_at <= now()
    order by candidate.next_attempt_at, candidate.order_id
    limit 1
    for update skip locked
  )
  returning target.order_id, target.buyer_email, target.buyer_name, target.attempts;
$$;

create function public.activate_scalev_order(order_key text, lease_attempt integer)
returns boolean
language plpgsql
set search_path = ''
as $$
declare
  purchase public.scalev_orders%rowtype;
begin
  select * into purchase
  from public.scalev_orders o
  where o.order_id = order_key and o.attempts = lease_attempt
    and o.order_received and o.paid and o.activated_at is null
  for update;
  if not found then return false; end if;

  insert into public.allowed_participants (email, full_name, is_active)
  values (purchase.buyer_email, coalesce(purchase.buyer_name, purchase.buyer_email), true)
  on conflict (email) do nothing;

  if not exists (
    select 1 from public.allowed_participants p where p.email = purchase.buyer_email and p.is_active
  ) then
    update public.scalev_orders
    set next_attempt_at = 'infinity', last_error = 'participant_inactive'
    where order_id = order_key;
    return false;
  end if;

  update public.scalev_orders
  set activated_at = now(), last_error = null
  where order_id = order_key;
  return true;
end;
$$;

revoke execute on function public.record_scalev_event(text, text, text, text, text, text),
  public.claim_scalev_order(text), public.activate_scalev_order(text, integer)
  from public, anon, authenticated;
grant execute on function public.record_scalev_event(text, text, text, text, text, text),
  public.claim_scalev_order(text), public.activate_scalev_order(text, integer)
  to service_role;
