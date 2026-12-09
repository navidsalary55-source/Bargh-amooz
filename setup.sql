create table lessons(id bigint generated always as identity primary key, title text not null, body text, media text, created_at timestamptz default now());
create table installs(id text primary key, first_seen timestamptz default now(), last_seen timestamptz default now());
alter table lessons enable row level security;
alter table installs enable row level security;
create function is_admin() returns boolean language sql stable as $$ select coalesce(auth.jwt()->>'email','')='navidsalary55@gmail.com' $$;
create policy read_all on lessons for select using (true);
create policy admin_write on lessons for all using (is_admin()) with check (is_admin());
create policy admin_stats on installs for select using (is_admin());
create function ping(device text) returns void language sql security definer set search_path=public as $$
 insert into installs(id) values(left(device,40)) on conflict(id) do update set last_seen=now() $$;
insert into storage.buckets(id,name,public) values('media','media',true);
create policy admin_media on storage.objects for all using (bucket_id='media' and is_admin()) with check (bucket_id='media' and is_admin());
