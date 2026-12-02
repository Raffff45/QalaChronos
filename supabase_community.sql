-- Run as project owner in Supabase SQL Editor. Safe to run again.
begin;
create table if not exists public.landmark_reviews (
  landmark_id text not null check (landmark_id in (
    'cathedral','theatre','circus','auezov_theatre','central_museum',
    'hotel_kazakhstan','kok_tobe_tower','republic_palace','sats_theatre','schoolchildren_palace')),
  user_id uuid not null references auth.users(id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  body text not null check (char_length(btrim(body)) between 1 and 1000),
  author_name text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (landmark_id, user_id)
);
create index if not exists landmark_reviews_order_idx
  on public.landmark_reviews (landmark_id, updated_at desc, user_id);

alter table public.landmark_reviews enable row level security;
revoke all on public.landmark_reviews from public, anon, authenticated;
grant select, delete on public.landmark_reviews to authenticated;
grant insert (landmark_id, user_id, rating, body) on public.landmark_reviews to authenticated;
grant update (rating, body) on public.landmark_reviews to authenticated;

drop policy if exists qala_reviews_read on public.landmark_reviews;
create policy qala_reviews_read on public.landmark_reviews for select to authenticated
  using ((select auth.uid()) is not null);
drop policy if exists qala_reviews_insert on public.landmark_reviews;
create policy qala_reviews_insert on public.landmark_reviews for insert to authenticated
  with check (user_id = (select auth.uid()));
drop policy if exists qala_reviews_update on public.landmark_reviews;
create policy qala_reviews_update on public.landmark_reviews for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
drop policy if exists qala_reviews_delete on public.landmark_reviews;
create policy qala_reviews_delete on public.landmark_reviews for delete to authenticated
  using (user_id = (select auth.uid()));

-- Names are display names only, never email addresses from auth records.
-- No privileged function or secret key is needed. The name is a snapshot of
-- the user's self-chosen display_name, not a verified legal identity.
create or replace function public.qala_review_stamp()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  new.author_name := left(btrim(coalesce(auth.jwt()->'user_metadata'->>'display_name', '')), 50);
  new.body := btrim(new.body);
  new.updated_at := now();
  if tg_op = 'INSERT' then new.created_at := now(); end if;
  return new;
end;
$$;
revoke all on function public.qala_review_stamp() from public, anon, authenticated;
drop trigger if exists qala_review_stamp_trigger on public.landmark_reviews;
create trigger qala_review_stamp_trigger before insert or update on public.landmark_reviews
for each row execute function public.qala_review_stamp();

-- Aggregate over all reviews, not just the current page.
create or replace function public.qala_review_summary(p_landmark_id text)
returns table (review_count bigint, average_rating numeric)
language sql stable security invoker set search_path = '' as $$
  select count(*), coalesce(round(avg(rating), 1), 0)
  from public.landmark_reviews where landmark_id = p_landmark_id;
$$;
revoke all on function public.qala_review_summary(text) from public, anon, authenticated;
grant execute on function public.qala_review_summary(text) to authenticated;
commit;
notify pgrst, 'reload schema';
begin;
create table if not exists public.qala_locations (id text primary key,lat float8 not null,lng float8 not null);
insert into public.qala_locations values
('cathedral',43.2588,76.9567),('theatre',43.2494,76.9458),('circus',43.2389,76.9172),('auezov_theatre',43.2414,76.9178),('central_museum',43.2358,76.9508),('hotel_kazakhstan',43.2444,76.9574),('kok_tobe_tower',43.2289,76.9761),('republic_palace',43.2432,76.9596),('sats_theatre',43.2214,76.8678),('schoolchildren_palace',43.2375,76.9589) on conflict(id) do update set lat=excluded.lat,lng=excluded.lng;
alter table public.qala_locations enable row level security;
revoke all on public.qala_locations from public,anon,authenticated;
create table if not exists public.qala_visits(user_id uuid references auth.users(id) on delete cascade,landmark_id text references public.qala_locations(id),visited_at timestamptz not null default now(),primary key(user_id,landmark_id));
alter table public.qala_visits enable row level security;
revoke all on public.qala_visits from public,anon,authenticated;
grant select on public.qala_visits to authenticated;
drop policy if exists qala_visit_own on public.qala_visits;
create policy qala_visit_own on public.qala_visits for select to authenticated using(user_id=(select auth.uid()));
create or replace function public.qala_check_in(p_landmark_id text,p_lat float8,p_lng float8,p_accuracy float8) returns void language plpgsql security definer set search_path='' as $$
declare loc public.qala_locations%rowtype; d float8;
begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 if p_lat is null or p_lng is null or p_accuracy is null or not(p_lat between -90 and 90 and p_lng between -180 and 180 and p_accuracy between 0 and 100) then raise exception 'Invalid GPS'; end if;
 select * into loc from public.qala_locations where id=p_landmark_id;
 if not found then raise exception 'Unknown landmark'; end if;
 d:=6371000*2*asin(sqrt(least(1.0,power(sin(radians(p_lat-loc.lat)/2),2)+cos(radians(loc.lat))*cos(radians(p_lat))*power(sin(radians(p_lng-loc.lng)/2),2))));
 if d>200 then raise exception 'Outside check-in radius'; end if;
 insert into public.qala_visits(user_id,landmark_id) values(auth.uid(),p_landmark_id) on conflict do nothing;
end; $$;
revoke all on function public.qala_check_in(text,float8,float8,float8) from public,anon,authenticated;
grant execute on function public.qala_check_in(text,float8,float8,float8) to authenticated;
alter table public.landmark_reviews add column if not exists photo_path text;
grant insert(photo_path),update(photo_path) on public.landmark_reviews to authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('qala-review-photos','qala-review-photos',false,5242880,array['image/png']) on conflict(id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;
drop policy if exists qala_photo_insert on storage.objects;
create policy qala_photo_insert on storage.objects for insert to authenticated with check(bucket_id='qala-review-photos' and (storage.foldername(name))[1]=(select auth.uid())::text and name ~ '^[0-9a-f-]{36}/[a-z_]+/[0-9]+[.]png$');
drop policy if exists qala_photo_read on storage.objects;
create policy qala_photo_read on storage.objects for select to authenticated using(bucket_id='qala-review-photos' and ((storage.foldername(name))[1]=(select auth.uid())::text or exists(select 1 from public.landmark_reviews r where r.photo_path=storage.objects.name)));
drop policy if exists qala_photo_delete on storage.objects;
create policy qala_photo_delete on storage.objects for delete to authenticated using(bucket_id='qala-review-photos' and (storage.foldername(name))[1]=(select auth.uid())::text and not exists(select 1 from public.landmark_reviews r where r.photo_path=storage.objects.name));
create or replace function public.qala_validate_review_photo() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if new.photo_path is not null and (new.photo_path !~ ('^'||new.user_id::text||'/'||new.landmark_id||'/[0-9]+[.]png$') or not exists(select 1 from storage.objects o where o.bucket_id='qala-review-photos' and o.name=new.photo_path)) then raise exception 'Invalid review photo'; end if;
 return new;
end; $$;
revoke all on function public.qala_validate_review_photo() from public,anon,authenticated;
drop trigger if exists qala_validate_photo on public.landmark_reviews;
create trigger qala_validate_photo before insert or update on public.landmark_reviews for each row execute function public.qala_validate_review_photo();
create table if not exists public.qala_reward_requests(user_id uuid primary key references auth.users(id) on delete cascade,gift_type text not null check(gift_type in ('hoodie','tshirt','mug')),clothing_size text check(clothing_size in ('XS','S','M','L','XL','XXL')),full_name text not null check(char_length(full_name) between 2 and 100),status text not null default 'pending' check(status in ('pending','approved','rejected','issued')),created_at timestamptz not null default now(),check((gift_type='mug' and clothing_size is null) or (gift_type<>'mug' and clothing_size is not null)));
alter table public.qala_reward_requests enable row level security;
revoke all on public.qala_reward_requests from public,anon,authenticated;
grant select on public.qala_reward_requests to authenticated;
drop policy if exists qala_reward_own on public.qala_reward_requests;
create policy qala_reward_own on public.qala_reward_requests for select to authenticated using(user_id=(select auth.uid()));
create or replace function public.qala_progress() returns jsonb language sql stable security definer set search_path='' as $$
select jsonb_build_object('visits',(select count(*) from public.qala_visits where user_id=auth.uid()),'reviews',(select count(*) from public.landmark_reviews where user_id=auth.uid()),'photos',(select count(*) from public.landmark_reviews r join public.qala_visits v using(user_id,landmark_id) where r.user_id=auth.uid() and exists(select 1 from storage.objects o where o.bucket_id='qala-review-photos' and o.name=r.photo_path)),'visited_ids',coalesce((select jsonb_agg(landmark_id) from public.qala_visits where user_id=auth.uid()),'[]'::jsonb),'request',(select jsonb_build_object('status',status,'gift',gift_type) from public.qala_reward_requests where user_id=auth.uid()));
$$;
revoke all on function public.qala_progress() from public,anon,authenticated;
grant execute on function public.qala_progress() to authenticated;
create or replace function public.qala_submit_reward(p_gift text,p_size text,p_name text) returns void language plpgsql security definer set search_path='' as $$
declare p jsonb;
begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 p:=public.qala_progress();
 if (p->>'visits')::int<>10 or (p->>'photos')::int<>10 then raise exception 'Requirements not met'; end if;
 insert into public.qala_reward_requests(user_id,gift_type,clothing_size,full_name) values(auth.uid(),p_gift,p_size,btrim(p_name));
end; $$;
revoke all on function public.qala_submit_reward(text,text,text) from public,anon,authenticated;
grant execute on function public.qala_submit_reward(text,text,text) to authenticated;
create or replace function public.qala_top_places() returns table(landmark_id text,visits bigint,reviews bigint,rating numeric) language sql stable security definer set search_path='' as $$
select l.id,coalesce(v.n,0),coalesce(r.n,0),coalesce(r.avg_rating,0) from public.qala_locations l left join (select q.landmark_id,count(*) n from public.qala_visits q group by q.landmark_id) v on v.landmark_id=l.id left join (select q.landmark_id,count(*) n,round(avg(q.rating),1) avg_rating from public.landmark_reviews q group by q.landmark_id) r on r.landmark_id=l.id;
$$;
revoke all on function public.qala_top_places() from public,anon,authenticated;
grant execute on function public.qala_top_places() to authenticated;
create or replace function public.qala_top_people(p_sort text default 'points') returns table(display_name text,visits bigint,reviews bigint,photos bigint,points bigint,is_me boolean) language sql stable security definer set search_path='' as $$
with v as (select q.user_id,count(*) n from public.qala_visits q group by q.user_id),r as (select q.user_id,count(*) n,count(*) filter(where exists(select 1 from storage.objects o where o.bucket_id='qala-review-photos' and o.name=q.photo_path)) np from public.landmark_reviews q group by q.user_id),s as (select u.id,coalesce(nullif(left(btrim(u.raw_user_meta_data->>'display_name'),50),''),'') nm,coalesce(v.n,0) nv,coalesce(r.n,0) nr,coalesce(r.np,0) np from auth.users u left join v on v.user_id=u.id left join r on r.user_id=u.id where v.n>0 or r.n>0)
select nm,nv,nr,np,10*nv+5*nr+3*np,id=auth.uid() from s order by case p_sort when 'visits' then nv when 'reviews' then nr else 10*nv+5*nr+3*np end desc,id limit 100;
$$;
revoke all on function public.qala_top_people(text) from public,anon,authenticated;
grant execute on function public.qala_top_people(text) to authenticated;
commit;
notify pgrst,'reload schema';
