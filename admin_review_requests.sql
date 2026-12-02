-- Run only in Supabase SQL Editor as project owner. Read-only admin check.
select q.user_id,q.full_name,q.gift_type,q.clothing_size,q.status,q.created_at,
 (select count(*) from public.qala_visits v where v.user_id=q.user_id) as current_visits,
 (select count(*) from public.landmark_reviews r join public.qala_visits v using(user_id,landmark_id)
  where r.user_id=q.user_id and exists(select 1 from storage.objects o where o.bucket_id='qala-review-photos' and o.name=r.photo_path)) as current_photo_reviews
from public.qala_reward_requests q order by q.created_at desc;
