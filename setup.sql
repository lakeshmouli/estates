create table profiles(id uuid primary key references auth.users on delete cascade,
  full_name text, phone text, role text not null default 'customer' check(role in('customer','admin')));
create function new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into profiles(id,full_name,phone) values(new.id,new.raw_user_meta_data->>'full_name',new.raw_user_meta_data->>'phone'); return new; end $$;
create trigger on_signup after insert on auth.users for each row execute function new_user();
create function is_admin() returns boolean language sql stable security definer set search_path=public as
$$ select exists(select 1 from profiles where id=auth.uid() and role='admin') $$;

create table properties(id bigint generated always as identity primary key,
  title text not null, category text not null, locality text not null,
  price numeric not null check(price>0), size text not null, description text,
  approval text, rera_no text, map_url text, photos text[] not null default '{}',
  sold boolean not null default false, created_at timestamptz default now());
create table enquiries(id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  property_id bigint references properties on delete set null,
  name text not null check(length(name)<=100), phone text not null check(length(phone)<=20),
  message text check(length(message)<=1000), consent boolean not null check(consent),
  status text not null default 'new', created_at timestamptz default now());

alter table profiles enable row level security;
alter table properties enable row level security;
alter table enquiries enable row level security;
create policy p1 on profiles for select using(id=auth.uid() or is_admin());
create policy r1 on properties for select using(true);
create policy r2 on properties for all using(is_admin()) with check(is_admin());
create policy e1 on enquiries for insert to authenticated with check(user_id=auth.uid() and status='new');
create policy e2 on enquiries for select using(user_id=auth.uid() or is_admin());
create policy e3 on enquiries for update using(is_admin()) with check(is_admin());
grant select on properties to anon, authenticated;
grant insert,update,delete on properties to authenticated;
grant select on profiles to authenticated;
grant select,insert,update on enquiries to authenticated;

insert into storage.buckets(id,name,public) values('photos','photos',true);
create policy s1 on storage.objects for insert to authenticated with check(bucket_id='photos' and public.is_admin());
