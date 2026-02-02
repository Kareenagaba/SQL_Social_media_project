-- SELECT username, COUNT(*) FROM users GROUP BY username HAVING COUNT(*) > 1;

-- Objective Question 1
-- Check for NULLs in users table
-- SELECT COUNT(*) AS null_usernames FROM users WHERE username IS NULL;

-- Check for duplicates (users with same username)
SELECT username, COUNT(*) as count
FROM users
GROUP BY username
HAVING count > 1;

desc users;


-- Make username NOT NULL
ALTER TABLE users
MODIFY username VARCHAR(255) NOT NULL;


-- select * from users;
-- use ig_clone;
-- show tables;		

select * from photos;
-- Check for NULLs
SELECT *
FROM photos
WHERE user_id IS NULL OR created_dat IS NULL;

-- Check for duplicates
SELECT image_url, COUNT(*) AS count
FROM photos
GROUP BY image_url
HAVING COUNT(*) > 1;

desc photos;


-- Check for duplicates
SELECT follower_id, followee_id, COUNT(*) AS count
FROM follows
GROUP BY follower_id, followee_id
HAVING COUNT(*) > 1;

-- Check for Nulls
SELECT *
FROM follows
WHERE follower_id IS NULL OR followee_id IS NULL OR created_at IS NULL;

-- Check for Nulls
SELECT *
FROM comments
WHERE comment_text IS NULL OR user_id IS NULL OR photo_id IS NULL OR created_at IS NULL;

select * from comments;
desc comments;

-- Check for duplicates
SELECT user_id, photo_id, COUNT(*) AS count
FROM likes
GROUP BY user_id, photo_id
HAVING COUNT(*) > 1;

-- Check for Nulls
SELECT *
FROM likes
WHERE user_id IS NULL OR photo_id IS NULL OR created_at IS NULL;

-- Check for duplicates
SELECT tag_name, COUNT(*) AS count
FROM tags
GROUP BY tag_name
HAVING COUNT(*) > 1;

-- Check for Nulls
SELECT *
FROM tags
WHERE tag_name IS NULL OR created_at IS NULL;

-- Check for duplicates
SELECT photo_id, tag_id, COUNT(*) AS count
FROM photo_tags
GROUP BY photo_id, tag_id
HAVING COUNT(*) > 1;


-- Check for Nulls
SELECT *
FROM photo_tags
WHERE photo_id IS NULL OR tag_id IS NULL;


SELECT 
    u.id AS user_id,
    u.username,
    COUNT(DISTINCT p.id) AS total_posts,
    COUNT(DISTINCT l.photo_id) AS total_likes,
    COUNT(DISTINCT c.id) AS total_comments
FROM users u
LEFT JOIN photos p ON u.id = p.user_id
LEFT JOIN likes l ON u.id = l.user_id
LEFT JOIN comments c ON u.id = c.user_id
GROUP BY u.id, u.username
ORDER BY total_posts DESC, total_likes DESC, total_comments DESC;

select * from photos where user_id=23;

select 
       round(avg(tag_count),2) as avg_Tag_Count
from (
    select p.id,
           count(pt.tag_id) as tag_count
	from photos p
    left join photo_tags pt on p.id = pt.photo_id
	group by p.id
) as total_tags;



select u.id as user_id,
       u.username,
       count(distinct u.id) as totalPosts,
       count(l.photo_id) as totalLikes,
       count(c.id) as totalComments,
       (count(l.photo_id) + count(c.id)) AS total_engagement,
    rank() over(order by(count(l.photo_id) + count(c.id)) desc) as engagement_rank
from users u
left join photos p on u.id = p.user_id
left join likes l on l.photo_id = p.id
left join comments c on c.photo_id = p.id
group by u.id, u.username
having total_engagement > 0
order by total_engagement desc;

select 
    u.id as user_id,
    u.username,
    count(distinct f1.followee_id) as total_following,
    count(distinct f2.follower_id) as total_followers
from users u
left join follows f1 on u.id = f1.follower_id    -- followings
left join follows f2 on u.id = f2.followee_id    -- followers
group by u.id, u.username
order by total_followers, total_following desc;


select * from users u left join follows f1 ON u.id = f1.follower_id;


select u.id as user_id,
       u.username,
       count(p.id) as totalPosts,
       sum(engagement.totalLikes) as total_likes,
       sum(engagement.totalComments) as total_comments,
       round( avg(engagement.totalLikes + engagement.totalComments),2) as avg_engagement
from users u
join photos p on u.id = p.user_id
left join (
	 select p.id as photo_id,
            count(l.user_id) as totalLikes,
            count(c.id) as totalComments
     from photos p
     left join likes l on l.photo_id = p.id
     left join comments c on c.photo_id = p.id
	 group by p.id
     ) engagement on p.id = engagement.photo_id
group by u.id, u.username
having totalPosts > 0
order by avg_engagement desc;


select u.id as user_id,
       u.username
from users u
left join likes l on u.id = l.user_id
where l.user_id is null;

-- Understand what each user posts about the most.
select u.id as user_id,
       u.username,
       t.tag_name,
       count(*) as tagCount
from users u
join photos p on u.id = p.user_id
join photo_tags pt on p.id = pt.photo_id
join tags t on pt.tag_id = t.id
group by u.id, u.username, t.tag_name
order by u.id, tagCount desc;

select t.tag_name,
       count(*) as tagUsageCount
from photo_tags pt
join tags t on pt.tag_id = t.id
group by t.tag_name
order by tagUsageCount desc
limit 10;

select 
    t.tag_name,
    count(distinct p.user_id) as user_count
from photo_tags pt
join tags t on pt.tag_id = t.id
join photos p on pt.photo_id = p.id
group by t.tag_name
order by user_count desc;

select 
    p.user_id,
    count(distinct p.id) as total_posts,
    count(distinct pt.tag_id) as unique_tags
from photos p
join photo_tags pt on p.id = pt.photo_id
group by p.user_id
order by total_posts desc, unique_tags desc
limit 10;

select 
    u.id as user_id,
    u.username,
    count(distinct p.id) as total_posts,
    count(distinct l.user_id) as total_likes_received,
    count(distinct c.id) as total_comments_received,
    count(distinct pt.tag_id) as unique_tags_used,
    ROUND((count(distinct l.user_id) + count(distinct c.id)) / count(distinct p.id), 2) AS avg_engagement_per_post
from users u
join photos p on u.id = p.user_id
left join likes l on l.photo_id = p.id
left join comments c on c.photo_id = p.id
left join photo_tags pt on pt.photo_id = p.id
group by u.id, u.username
having total_posts > 0
order by avg_engagement_per_post desc;

select 
    u.id as user_id,
    u.username,
    count(distinct l.user_id) as total_likes,
    count(distinct c.id) as total_comments,
    count(distinct pt.tag_id) as total_photo_tags
from users u
join photos p on u.id = p.user_id
left join likes l on l.photo_id = p.id
left join comments c on c.photo_id = p.id
left join photo_tags pt on pt.photo_id = p.id
group by u.id, u.username
order by total_likes desc;

select 
    u.id as user_id,
    u.username,
    count(distinct l.user_id) as likes_in_month,
    count(distinct c.id) as comments_in_month,
    (count(distinct l.user_id) + count(distinct c.id)) as total_engagement,
    rank() over(order by (count(distinct l.user_id) + count(distinct c.id)) desc) as engagement_rank
from users u
join photos p on u.id = p.user_id
left join likes l on l.photo_id = p.id and month(l.created_at) = month(curdate()) and year(l.created_at) = 2025
left join comments c on c.photo_id = p.id and month(c.created_at) = month(curdate()) and year(c.created_at) = 2025
group by u.id, u.username
having total_engagement > 0
order by total_engagement desc;


-- Step 1: CTE to get likes count per photo
with photo_like_count as (
    select 
        l.photo_id,
        count(*) as like_count
    from likes l
    group by l.photo_id
),
-- Step 2: CTE to calculate avg likes per hashtag
tag_avg_likes as (
    select 
        t.tag_name,
        avg(pl.like_count) as avg_likes
    from photo_tags pt
    join tags t on pt.tag_id = t.id
    join photo_like_count pl on pt.photo_id = pl.photo_id
    group by t.tag_name
)
-- Step 3: Select top hashtags by average likes
select 
    tag_name,
    ROUND(avg_likes, 2) as avg_likes
from tag_avg_likes
order by avg_likes desc
limit 10;

select * from follows;

select 
    f1.follower_id as user_id,
    u1.username as user_name,
    f1.followee_id as followed_user_id,
    u2.username as followed_username,
    f1.created_at as followed_at,
    f2.created_at as was_followed_at
from follows f1
join follows f2 
    on f1.follower_id = f2.followee_id 
   and f1.followee_id = f2.follower_id
   -- and f1.created_at > f2.created_at
join users u1 on f1.follower_id = u1.id
join users u2 on f1.followee_id = u2.id
order by f1.created_at;

select 
    f1.follower_id as user_id,
    u1.username,
    f1.followee_id as followed_user_id,
    u2.username as followed_username
from follows f1
join follows f2 
    on f1.follower_id = f2.followee_id 
   and f1.followee_id = f2.follower_id
join users u1 on f1.follower_id = u1.id
join users u2 on f1.followee_id = u2.id
ORDER BY user_id;
select 
    u.id as user_id, u.username,
    count(distinct l.photo_id) as total_likes,
    count(distinct c.id) as total_comments,
    count(distinct p.id) as total_posts,
    (count(distinct l.photo_id) + count(distinct c.id) + count(distinct p.id)) as total_engagement,
    rank() over (order by 
        (count(distinct l.photo_id) + count(distinct c.id) + count(distinct p.id)) desc
    ) as engagement_rank
from users u
left join photos p on u.id = p.user_id
left join likes l on l.photo_id = p.id
left join comments c on c.photo_id = p.id
group by u.id, u.username
order by total_engagement desc
limit 10;

select 
    u.id as user_id,
    u.username
from users u
left join photos p on u.id = p.user_id
left join likes l on u.id = l.user_id
left join comments c on u.id = c.user_id
where p.id is null
  and l.photo_id is null
  and c.photo_id is null;


use ig_clone;

SELECT 
    t.tag_name,
    COUNT(DISTINCT l.user_id) AS total_likes,
    COUNT(DISTINCT c.id) AS total_comments,
    COUNT(DISTINCT pt.photo_id) AS tagged_photos,
    ROUND(
        (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) / COUNT(DISTINCT pt.photo_id),
        2
    ) AS avg_engagement_per_post
FROM tags t
JOIN photo_tags pt ON t.id = pt.tag_id
LEFT JOIN likes l ON pt.photo_id = l.photo_id
LEFT JOIN comments c ON pt.photo_id = c.photo_id
GROUP BY t.tag_name
ORDER BY avg_engagement_per_post DESC
LIMIT 10;

select 
    hour(p.created_dat) as posting_hour,
    count(distinct l.user_id) as total_likes,
    count(distinct c.id) as total_comments,
    count(distinct p.id) as total_posts,
    ROUND(
        (count(distinct l.user_id) + count(distinct c.id)) / count(distinct p.id),2) as avg_engagement_per_post
from photos p
left join likes l on l.photo_id = p.id
left join comments c on c.photo_id = p.id
group by posting_hour
order by posting_hour;


use ig_cone;

select 
    u.id as user_id,
    u.username,
    count(distinct f.follower_id) as follower_count,
    count(distinct p.id) as total_posts,
    count(distinct l.user_id) as total_likes,
    count(distinct c.id) as total_comments,
    ROUND(
        (count(distinct l.user_id) + count(distinct c.id)) / nullif(count(distinct p.id), 0),
        2
    ) as avg_engagement_per_post
from users u
left join follows f on u.id = f.followee_id
left join photos p on u.id = p.user_id
left join likes l on p.id = l.photo_id
left join comments c on p.id = c.photo_id
group by u.id, u.username
having follower_count > 10 and avg_engagement_per_post > 20
order by follower_count desc, avg_engagement_per_post desc
limit 10;


select 
    u.id as user_id,
    u.username,
    count(distinct p.id) as posts,
    count(distinct l.photo_id) as likes_given,
    count(distinct c.id) as comments_made,
    case
        when count(distinct p.id) > 5 and count(distinct l.photo_id) > 10 
									  and count(distinct c.id) > 10 then 'Highly Engaged'
        when count(distinct p.id) between 1 and 5 then 'Moderately Engaged'
        else 'Low Engaged'
    end as engagement_segment
from users u
left join photos p on u.id = p.user_id
left join likes l on u.id = l.user_id
left join comments c on u.id = c.user_id
group by u.id, u.username;


create table ad_campaigns (
    campaign_id INT,
    campaign_name VARCHAR(100),
    impressions INT,
    clicks INT,
    conversions INT,
    spend DECIMAL(10,2),
    start_date DATE,
    end_date DATE
);


select 
    campaign_name,
    impressions,
    clicks,
    conversions,
    spend,
    round(clicks / nullif(impressions, 0) * 100, 2) as ClickThroughRate_percent,
    round(conversions / nullif(clicks, 0) * 100, 2) as ConversionRate_percent,
    round(spend / nullif(clicks, 0), 2) as CostPerClick,
    round(spend / nullif(conversions, 0), 2) as CostPerAction
from ad_campaigns;

select 
    u.id,
    u.username,
    count(distinct f.follower_id) AS follower_count,
    count(distinct p.id) AS total_posts,
    count(distinct l.user_id) AS total_likes_received,
    count(distinct c.id) AS total_comments_received,
    round((count(distinct l.user_id) + count(distinct c.id)) / NULLIF(count(distinct p.id), 0), 2) AS avg_engagement
from users u
left join follows f on f.followee_id = u.id
left join photos p on p.user_id = u.id
left join likes l on l.photo_id = p.id
left join comments c on c.photo_id = p.id
group by u.id, u.username
having follower_count > 20 and avg_engagement > 25
order by avg_engagement desc, follower_count desc
limit 10;
