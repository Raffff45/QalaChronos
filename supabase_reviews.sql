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
