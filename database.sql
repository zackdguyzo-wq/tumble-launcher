create table profiles(id uuid primary key references auth.users on delete cascade, email text, role text not null default 'user' check(role in('user','publisher','admin')));
create table games(id uuid primary key default gen_random_uuid(), owner uuid not null default auth.uid() references profiles on delete cascade,
  name text not null check(char_length(name) between 1 and 45), genre text check(char_length(genre)<=35), descr text check(char_length(descr)<=160),
  url text not null check(url ~* '^https?://'), created_at timestamptz default now());
create table applications(user_id uuid primary key default auth.uid() references profiles on delete cascade,
  studio text not null check(char_length(studio)<=60), message text not null check(char_length(message)<=800), status text not null default 'pending' check(status in('pending','approved','rejected')));
create table library(user_id uuid default auth.uid() references profiles on delete cascade, game_id uuid references games on delete cascade,
  fav boolean default false, plays int default 0, last bigint default 0, primary key(user_id,game_id));

create function my_role() returns text language sql stable security definer set search_path=public as $$ select role from profiles where id=auth.uid() $$;
create function new_user() returns trigger language plpgsql security definer set search_path=public as $$ begin insert into profiles(id,email) values(new.id,new.email); return new; end $$;
create trigger on_signup after insert on auth.users for each row execute function new_user();
create function decide(uid uuid, ok boolean) returns void language plpgsql security definer set search_path=public as $$
begin
  if my_role() is distinct from 'admin' then raise exception 'non autorizzato'; end if;
  update applications set status=case when ok then 'approved' else 'rejected' end where user_id=uid;
  if ok then update profiles set role='publisher' where id=uid and role='user'; end if;
end $$;

alter table profiles enable row level security;
alter table games enable row level security;
alter table applications enable row level security;
alter table library enable row level security;
create policy p_read on profiles for select using(id=auth.uid() or my_role()='admin');
create policy g_read on games for select using(true);
create policy g_add on games for insert with check(owner=auth.uid() and my_role() in('publisher','admin'));
create policy g_edit on games for update using(owner=auth.uid() and my_role() in('publisher','admin')) with check(owner=auth.uid());
create policy g_del on games for delete using((owner=auth.uid() and my_role() in('publisher','admin')) or my_role()='admin');
create policy a_add on applications for insert with check(user_id=auth.uid() and status='pending');
create policy a_read on applications for select using(user_id=auth.uid() or my_role()='admin');
create policy l_all on library for all using(user_id=auth.uid()) with check(user_id=auth.uid());
