-- Solo para demostración con datos ficticios: las políticas permiten acceso anónimo.
create table if not exists public.positions (
  id bigint generated always as identity primary key,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  created_at timestamptz not null default clock_timestamp()
);

create table if not exists public.braking_events (
  id bigint generated always as identity primary key,
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  magnitude double precision not null check (magnitude >= 0),
  simulated boolean not null,
  is_alert boolean not null default false,
  created_at timestamptz not null default clock_timestamp(),
  check ((latitude is null) = (longitude is null))
);

create table if not exists public.messages (
  id bigint generated always as identity primary key,
  sender text not null check (sender in ('conductor', 'supervisor', 'sistema')),
  body text not null check (length(trim(body)) between 1 and 2000),
  created_at timestamptz not null default clock_timestamp()
);

create or replace function public.classify_braking_event()
returns trigger language plpgsql set search_path = public as $$
begin
  perform pg_advisory_xact_lock(827341);
  new.created_at := clock_timestamp();
  new.is_alert := exists (
    select 1 from public.braking_events
    where created_at <= new.created_at
      and created_at > new.created_at - interval '1 minute'
  );
  return new;
end;
$$;

create or replace function public.notify_braking_event()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.is_alert then
    insert into public.messages (sender, body)
    values ('sistema', 'Alerta de conducción brusca: dos frenazos en menos de un minuto.');
  end if;
  return new;
end;
$$;

drop trigger if exists classify_braking on public.braking_events;
create trigger classify_braking before insert on public.braking_events
for each row execute function public.classify_braking_event();

drop trigger if exists notify_braking on public.braking_events;
create trigger notify_braking after insert on public.braking_events
for each row execute function public.notify_braking_event();

alter table public.positions enable row level security;
alter table public.braking_events enable row level security;
alter table public.messages enable row level security;

revoke all on public.positions, public.braking_events, public.messages from anon, authenticated;
grant select, insert on public.positions, public.braking_events, public.messages to anon;
grant usage, select on sequence public.positions_id_seq,
  public.braking_events_id_seq, public.messages_id_seq to anon;

drop policy if exists demo_read_positions on public.positions;
create policy demo_read_positions on public.positions for select to anon using (true);
drop policy if exists demo_insert_positions on public.positions;
create policy demo_insert_positions on public.positions for insert to anon with check (true);
drop policy if exists demo_read_events on public.braking_events;
create policy demo_read_events on public.braking_events for select to anon using (true);
drop policy if exists demo_insert_events on public.braking_events;
create policy demo_insert_events on public.braking_events for insert to anon with check (true);
drop policy if exists demo_read_messages on public.messages;
create policy demo_read_messages on public.messages for select to anon using (true);
drop policy if exists demo_insert_messages on public.messages;
create policy demo_insert_messages on public.messages for insert to anon
with check (sender in ('conductor', 'supervisor'));

do $$
declare table_name text;
begin
  foreach table_name in array array['positions', 'braking_events', 'messages'] loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public'
        and tablename = table_name
    ) then
      execute format('alter publication supabase_realtime add table public.%I', table_name);
    end if;
  end loop;
end;
$$;
