-- ==============================================================
-- SQL + GenAI Mini Project : Social Media Analytics
-- Dataset : Social_Media
-- Student Name : ______________________
-- ==============================================================

-- 🚀 SETUP INSTRUCTIONS (MUST DO FIRST)
-- ==============================================================
-- Before solving this project, make sure you create and load the dataset.
--
-- STEP 1: Open your SQL client (MySQL Workbench, DBeaver, or SQLite Studio).
-- STEP 2: Run the provided dataset file:
--         social_media_analytics_dataset.sql
--
-- This script will:
--   ✅ Create a new database named `Social_Media`
--   ✅ Create all 7 tables (users, posts, comments, likes, followers, hashtags, post_hashtags)
--   ✅ Insert ~7,000 synthetic rows for analysis
--
-- STEP 3: After successful execution, Your Code the database:
--         USE Social_Media;
--
-- STEP 4: Verify the tables:
--         SHOW TABLES;
--         Your Code COUNT(*) FROM users;
--         Your Code COUNT(*) FROM posts;
--
-- Once you confirm the data is loaded, you can proceed to attempt all project queries.
-- ==============================================================

USE Social_Media;
show tables;

-- ==============================================================
-- IMPORTANT: BEFORE USING GenAI FOR QUERY GENERATION
-- ==============================================================
-- To help the AI generate accurate SQL, you MUST first share your schema.
-- Paste the following context into ChatGPT (or any GenAI tool) BEFORE you ask your prompts:

/*
You are an expert SQL assistant.  
Before answering any question, refer strictly to the database schema provided below.  
All SQL queries, joins, and analyses must be based ONLY on this schema — table names, column names, and relationships mentioned here.  
Do not assume any extra tables or columns unless explicitly stated.  
If a question is ambiguous, clarify it using the schema context rather than inventing new fields.  
Once you understand the schema, wait for my analytical question and generate the most accurate SQL query for it.

Tables and Key Columns:
  1. users(user_id, username, join_date, country)
  2. posts(post_id, user_id, content, created_at)
  3. comments(comment_id, post_id, user_id, comment_text, created_at)
  4. likes(like_id, post_id, user_id, created_at)
  5. followers(follower_id, user_id, follower_user_id, follow_date)
  6. hashtags(hashtag_id, tag_name, category)
  7. post_hashtags(id, post_id, hashtag_id)

Relationships:
  • Each user can create multiple posts.
  • Each post can have multiple likes and comments.
  • Users can follow each other (self-join in followers table).
  • Posts can be tagged with multiple hashtags (many-to-many via post_hashtags).
*/

-- Once you paste the schema, THEN use prompts like:
--   "Generate SQL to find top 10 active users combining posts and comments."
--   "Find trending hashtags used in more than 20 posts."
-- ==============================================================




-- ==============================================================
-- Q1. Most Active Users (Posts + Comments)
-- ==============================================================
-- Objective : Find top 10 users based on combined number of posts and comments.
-- Example GenAI Prompt :
--   "Write SQL to find top 10 active users combining posts and comments count."
-- Write your query below 👇
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.user_id,
    u.username,
    COUNT(DISTINCT p.post_id) AS total_posts,
    COUNT(DISTINCT c.comment_id) AS total_comments,
    COUNT(DISTINCT p.post_id) + COUNT(DISTINCT c.comment_id) AS total_activity
FROM users u
LEFT JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN comments c
    ON u.user_id = c.user_id
GROUP BY u.user_id, u.username
ORDER BY total_activity DESC
LIMIT 10;


-- Solution Summary -- 
-- "The first analysis identifies the most active users by combining the number of posts and comments.

-- I used LEFT JOINs to connect users with posts and comments, counted the activities, and then ordered the results by total activity.

-- This can help a social media platform identify its most active users."


-- ==============================================================
-- Q2. Most Liked Posts and Creators
-- ==============================================================
-- Objective : Identify posts with maximum likes along with their creator.
-- Example GenAI Prompt :
--   "Show top 10 posts with most likes and username."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    p.post_id,
    u.username,
    COUNT(l.like_id) AS total_likes
FROM posts p
JOIN users u
    ON p.user_id = u.user_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
GROUP BY p.post_id, u.username
ORDER BY total_likes DESC
LIMIT 10;



-- Solution Summary -- 
-- "The second analysis identifies the most-liked posts and their creators.

-- I joined the posts, users, and likes tables and counted the likes for each post.

-- This helps identify content that receives the highest level of audience engagement."


-- ==============================================================
-- Q3. Top Countries by Average Engagement
-- ==============================================================
-- Objective : Find countries with the highest average likes per post.
-- Example GenAI Prompt :
--   "Which countries have highest average likes per post?"
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.country,
    ROUND(AVG(IFNULL(l.like_count,0)),2) AS avg_likes_per_post
FROM users u
JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN
(
    SELECT
        post_id,
        COUNT(*) AS like_count
    FROM likes
    GROUP BY post_id
) l
ON p.post_id = l.post_id
GROUP BY u.country
ORDER BY avg_likes_per_post DESC;



-- Solution Summary -- 


-- ==============================================================
-- Q4. Trending Hashtags (Used in >20 Posts)
-- ==============================================================
-- Objective : Find hashtags that appear in more than 20 posts.
-- Example GenAI Prompt :
--   "Find hashtags used in more than 20 posts."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    h.tag_name,
    COUNT(ph.post_id) AS total_posts
FROM hashtags h
JOIN post_hashtags ph
    ON h.hashtag_id = ph.hashtag_id
GROUP BY h.hashtag_id, h.tag_name
HAVING COUNT(ph.post_id) > 20
ORDER BY total_posts DESC;



-- Solution Summary -- "Another important analysis is trending hashtags.

-- I joined the hashtags and post_hashtags tables and counted how many posts were associated with each hashtag.

-- I then used a HAVING condition to identify hashtags used in more than 20 posts.

-- This can help businesses and content teams identify popular topics and trends."


-- ==============================================================
-- Q5. Top Influencers (Users with Most Followers)
-- ==============================================================
-- Objective : List users with the highest follower count.
-- Example GenAI Prompt :
--   "Find users with maximum followers."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.user_id,
    u.username,
    COUNT(f.follower_user_id) AS followers
FROM users u
LEFT JOIN followers f
    ON u.user_id = f.user_id
GROUP BY u.user_id, u.username
ORDER BY followers DESC
LIMIT 10;



-- Solution Summary -- 
-- "I also analyzed follower data to identify the top influencers.

-- I joined the users and followers tables, counted followers for each user, and sorted the results in descending order.

-- This analysis can help a business identify influential users who may be valuable for promotions or collaborations."


-- ==============================================================
-- Q6. Followers Who Never Interacted
-- ==============================================================
-- Objective : Identify users who follow others but have never liked or commented.
-- Example GenAI Prompt :
--   "Show users who follow others but never interacted."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.user_id,
    u.username
FROM users u
JOIN followers f
    ON u.user_id = f.follower_user_id
LEFT JOIN likes l
    ON u.user_id = l.user_id
LEFT JOIN comments c
    ON u.user_id = c.user_id
WHERE l.like_id IS NULL
AND c.comment_id IS NULL
GROUP BY u.user_id, u.username;



-- Solution Summary -- 


-- ==============================================================
-- Q7. Hashtags with Highest Engagement
-- ==============================================================
-- Objective : Calculate total engagement (likes + comments) for each hashtag.
-- Example GenAI Prompt :
--   "Calculate engagement score per hashtag."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    h.tag_name,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments,
    COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id) AS engagement
FROM hashtags h
JOIN post_hashtags ph
    ON h.hashtag_id = ph.hashtag_id
LEFT JOIN likes l
    ON ph.post_id = l.post_id
LEFT JOIN comments c
    ON ph.post_id = c.post_id
GROUP BY h.hashtag_id, h.tag_name
ORDER BY engagement DESC;



-- Solution Summary -- 
-- "I also calculated hashtag engagement by combining likes and comments, 
-- which gives a broader view of content performance."


-- ==============================================================
-- Q8. Busiest Posting Hours or Days
-- ==============================================================
-- Objective : Find which hour/day sees most posting activity.
-- Example GenAI Prompt :
--   "Write SQL to show which hour or weekday sees most posts."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    HOUR(created_at) AS posting_hour,
    COUNT(*) AS total_posts
FROM posts
GROUP BY HOUR(created_at)
ORDER BY total_posts DESC;

SELECT
    DAYNAME(created_at) AS posting_day,
    COUNT(*) AS total_posts
FROM posts
GROUP BY DAYNAME(created_at)
ORDER BY total_posts DESC;

-- Solution Summary -- 


-- ==============================================================
-- Q9. Inactive Users
-- ==============================================================
-- Objective : Find users who have never posted, liked, or commented.
-- Example GenAI Prompt :
--   "Find users who have never posted, liked, or commented."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.user_id,
    u.username
FROM users u
LEFT JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN likes l
    ON u.user_id = l.user_id
LEFT JOIN comments c
    ON u.user_id = c.user_id
WHERE p.post_id IS NULL
AND l.like_id IS NULL
AND c.comment_id IS NULL;



-- Solution Summary -- 


-- ==============================================================
-- Q10. Top Countries with Most Influencers
-- ==============================================================
-- Objective : Identify countries with the highest number of influencers.
-- Example GenAI Prompt :
--   "Generate SQL to find countries that have the most followed users."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.country,
    COUNT(DISTINCT u.user_id) AS influencer_count
FROM users u
JOIN followers f
    ON u.user_id = f.user_id
GROUP BY u.country
ORDER BY influencer_count DESC;



-- Solution Summary -- 


-- ==============================================================
-- BONUS CHALLENGES
-- ==============================================================
-- 1. Engagement rate = (likes + comments) / posts
-- 2. Mutual followers
-- 3. Most used hashtags by top 5 influencers
-- 4. Country-wise engagement leaderboard
-- --------------------------------------------------------------
#1
SELECT
    u.username,
    COUNT(DISTINCT p.post_id) AS total_posts,
    COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id) AS engagement,
    ROUND(
        (COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id))
        / NULLIF(COUNT(DISTINCT p.post_id),0),
        2
    ) AS engagement_rate
FROM users u
LEFT JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
LEFT JOIN comments c
    ON p.post_id = c.post_id
GROUP BY u.user_id, u.username
ORDER BY engagement_rate DESC;

#2
SELECT
    f1.user_id,
    f1.follower_user_id
FROM followers f1
JOIN followers f2
ON f1.user_id = f2.follower_user_id
AND f1.follower_user_id = f2.user_id;

#3
SELECT
    h.tag_name,
    COUNT(*) AS usage_count
FROM hashtags h
JOIN post_hashtags ph
    ON h.hashtag_id = ph.hashtag_id
JOIN posts p
    ON ph.post_id = p.post_id
JOIN
(
    SELECT user_id
    FROM followers
    GROUP BY user_id
    ORDER BY COUNT(follower_user_id) DESC
) AS top_users
ON p.user_id = top_users.user_id
GROUP BY h.tag_name
ORDER BY usage_count DESC
LIMIT 5;


#4
SELECT
    u.country,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments,
    COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id) AS engagement
FROM users u
JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
LEFT JOIN comments c
    ON p.post_id = c.post_id
GROUP BY u.country
ORDER BY engagement DESC;

-- ==============================================================
-- REFLECTION
-- ==============================================================
-- 1. How did GenAI assist you in solving these queries?
-- 2. What optimization tips did you learn?
-- 3. What business insights stood out to you?
-- ==============================================================