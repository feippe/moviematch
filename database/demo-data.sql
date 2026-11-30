-- MovieMatch demo data: test accounts, profiles and swipes for demos and testing.
-- Run it AFTER schema.sql and sample-movies.sql (the swipes need the movies).
-- It is safe to run more than once (INSERT IGNORE). It does not use fixed ids.
--
-- All accounts use the password: demo1234
--   demo@feippe.com    Bob   (male, wants any)       community feippe.com
--   ana@feippe.com     Ana   (female, wants any)     community feippe.com
--   carla@feippe.com   Carla (female, wants male)    community feippe.com
--   dan@feippe.com     Dan   (male, wants female)    community feippe.com
--   eva@feippe.com     Eva   (female, wants female)  community feippe.com
--   fran@feippe.com    Fran  (male, wants any)       community feippe.com
--   gina@other.edu     Gina  (female, wants any)     community other.edu (never matches the others)
-- Profile photos are links to pravatar.cc, so no files in uploads/ are needed.
-- Swipes for a movie that is not in the movies table are skipped.
-- The last statement creates the matches, with the same query as update_matches().

INSERT IGNORE INTO communities (domain, created_at) VALUES
    ('feippe.com', UTC_TIMESTAMP()),
    ('other.edu', UTC_TIMESTAMP());

INSERT IGNORE INTO users (email, password_hash, community_id, role, email_verified_at, blocked_at, created_at) VALUES
    ('demo@feippe.com', '$2y$10$oTnxc.MhY.komNrlhwyaNelGhPOKmt78NtkkEvG6vAnurDGK3RIYe', (SELECT id FROM communities WHERE domain = 'feippe.com'), 'user', UTC_TIMESTAMP(), NULL, UTC_TIMESTAMP()),
    ('fran@feippe.com', '$2y$10$oTnxc.MhY.komNrlhwyaNelGhPOKmt78NtkkEvG6vAnurDGK3RIYe', (SELECT id FROM communities WHERE domain = 'feippe.com'), 'user', UTC_TIMESTAMP(), NULL, UTC_TIMESTAMP()),
    ('eva@feippe.com', '$2y$10$oTnxc.MhY.komNrlhwyaNelGhPOKmt78NtkkEvG6vAnurDGK3RIYe', (SELECT id FROM communities WHERE domain = 'feippe.com'), 'user', UTC_TIMESTAMP(), NULL, UTC_TIMESTAMP()),
    ('dan@feippe.com', '$2y$10$oTnxc.MhY.komNrlhwyaNelGhPOKmt78NtkkEvG6vAnurDGK3RIYe', (SELECT id FROM communities WHERE domain = 'feippe.com'), 'user', UTC_TIMESTAMP(), NULL, UTC_TIMESTAMP()),
    ('carla@feippe.com', '$2y$10$oTnxc.MhY.komNrlhwyaNelGhPOKmt78NtkkEvG6vAnurDGK3RIYe', (SELECT id FROM communities WHERE domain = 'feippe.com'), 'user', UTC_TIMESTAMP(), NULL, UTC_TIMESTAMP()),
    ('ana@feippe.com', '$2y$10$oTnxc.MhY.komNrlhwyaNelGhPOKmt78NtkkEvG6vAnurDGK3RIYe', (SELECT id FROM communities WHERE domain = 'feippe.com'), 'user', UTC_TIMESTAMP(), NULL, UTC_TIMESTAMP()),
    ('gina@other.edu', '$2y$10$oTnxc.MhY.komNrlhwyaNelGhPOKmt78NtkkEvG6vAnurDGK3RIYe', (SELECT id FROM communities WHERE domain = 'other.edu'), 'user', UTC_TIMESTAMP(), NULL, UTC_TIMESTAMP());

INSERT IGNORE INTO profiles (user_id, name, birth_date, sex, photo_path, match_mode, match_with, created_at, updated_at) VALUES
    ((SELECT id FROM users WHERE email = 'demo@feippe.com'), 'Bob', '1990-06-15', 'male', 'https://i.pravatar.cc/150?img=12', 'one_to_one', 'any', UTC_TIMESTAMP(), UTC_TIMESTAMP()),
    ((SELECT id FROM users WHERE email = 'fran@feippe.com'), 'Fran', '2000-09-09', 'male', 'https://i.pravatar.cc/150?img=33', 'one_to_one', 'any', UTC_TIMESTAMP(), UTC_TIMESTAMP()),
    ((SELECT id FROM users WHERE email = 'eva@feippe.com'), 'Eva', '2002-05-17', 'female', 'https://i.pravatar.cc/150?img=44', 'one_to_one', 'female', UTC_TIMESTAMP(), UTC_TIMESTAMP()),
    ((SELECT id FROM users WHERE email = 'dan@feippe.com'), 'Dan', '1998-11-05', 'male', 'https://i.pravatar.cc/150?img=15', 'one_to_one', 'female', UTC_TIMESTAMP(), UTC_TIMESTAMP()),
    ((SELECT id FROM users WHERE email = 'carla@feippe.com'), 'Carla', '2001-01-30', 'female', 'https://i.pravatar.cc/150?img=45', 'one_to_one', 'male', UTC_TIMESTAMP(), UTC_TIMESTAMP()),
    ((SELECT id FROM users WHERE email = 'ana@feippe.com'), 'Ana', '2000-03-12', 'female', 'https://i.pravatar.cc/150?img=47', 'one_to_one', 'any', UTC_TIMESTAMP(), UTC_TIMESTAMP()),
    ((SELECT id FROM users WHERE email = 'gina@other.edu'), 'Gina', '2000-12-25', 'female', 'https://i.pravatar.cc/150?img=48', 'one_to_one', 'any', UTC_TIMESTAMP(), UTC_TIMESTAMP());

INSERT IGNORE INTO swipes (user_id, movie_id, decision, swiped_at)
SELECT u.id, m.id, t.decision, UTC_TIMESTAMP()
FROM (
    SELECT 'demo@feippe.com' AS email, 13 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 120 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 155 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 278 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 603 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 680 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1726 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 14836 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 26817 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 27205 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 70160 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 83533 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 131631 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 131634 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 157336 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 299534 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 299536 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 354912 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 432836 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 656908 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 693134 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 695721 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 755898 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 791523 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 891621 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 940721 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 969681 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 980431 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1003596 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1058424 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1083381 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1084244 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1084409 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1101383 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1101412 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1108427 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1117898 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1131943 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1142913 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1148365 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1153576 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1185344 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1204680 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1228834 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1234139 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1244523 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1263337 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1275779 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1283515 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1286656 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1288445 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1291595 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1294189 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1300968 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1310458 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1315772 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1339713 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1368337 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1375646 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1384216 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1400837 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1400940 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1419406 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1422041 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1423191 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1437511 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1465063 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1496696 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1507696 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1514026 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1543469 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1551025 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1562642 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1567605 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1568060 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1571955 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1595124 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1595325 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1596275 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1599184 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1615596 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1616687 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1644210 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1741617 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1765072 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'demo@feippe.com' AS email, 1813355 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'fran@feippe.com' AS email, 120 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'fran@feippe.com' AS email, 238 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'fran@feippe.com' AS email, 603 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'fran@feippe.com' AS email, 27205 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'fran@feippe.com' AS email, 157336 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'eva@feippe.com' AS email, 238 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'eva@feippe.com' AS email, 603 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'eva@feippe.com' AS email, 27205 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'eva@feippe.com' AS email, 157336 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'dan@feippe.com' AS email, 13 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'dan@feippe.com' AS email, 155 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'dan@feippe.com' AS email, 603 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'dan@feippe.com' AS email, 27205 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'dan@feippe.com' AS email, 157336 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 13 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 120 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 603 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 680 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1726 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 27205 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 157336 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 656908 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 969681 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1003596 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1058424 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1101412 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1185344 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1228834 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1244523 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1263337 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1283515 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1288445 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1294189 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1300968 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1368337 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1400837 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1422041 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1423191 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1507696 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1514026 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1551025 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1562642 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1567605 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1568060 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1595124 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1599184 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1616687 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1741617 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'carla@feippe.com' AS email, 1813355 AS tmdb_id, 'no' AS decision UNION ALL
    SELECT 'ana@feippe.com' AS email, 238 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'ana@feippe.com' AS email, 603 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'ana@feippe.com' AS email, 27205 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'ana@feippe.com' AS email, 157336 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'gina@other.edu' AS email, 238 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'gina@other.edu' AS email, 603 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'gina@other.edu' AS email, 27205 AS tmdb_id, 'yes' AS decision UNION ALL
    SELECT 'gina@other.edu' AS email, 157336 AS tmdb_id, 'yes' AS decision
) t
JOIN users u  ON u.email = t.email
JOIN movies m ON m.tmdb_id = t.tmdb_id;

-- matches for the demo accounts (same rules as update_matches in src/matching.php)
INSERT INTO matches (user_a_id, user_b_id, shared_count, created_at)
SELECT a.user_id, b.user_id, COUNT(*), UTC_TIMESTAMP()
FROM swipes a
JOIN swipes b    ON b.movie_id = a.movie_id AND b.user_id > a.user_id
JOIN users ua    ON ua.id = a.user_id
JOIN users ub    ON ub.id = b.user_id
JOIN profiles pa ON pa.user_id = a.user_id
JOIN profiles pb ON pb.user_id = b.user_id
WHERE a.decision = 'yes'
  AND b.decision = 'yes'
  AND ua.community_id = ub.community_id
  AND ua.email_verified_at IS NOT NULL AND ub.email_verified_at IS NOT NULL
  AND ua.blocked_at IS NULL AND ub.blocked_at IS NULL
  AND pa.photo_path IS NOT NULL AND pb.photo_path IS NOT NULL
  AND (pa.match_with = 'any' OR pa.match_with = pb.sex)
  AND (pb.match_with = 'any' OR pb.match_with = pa.sex)
GROUP BY a.user_id, b.user_id
HAVING COUNT(*) >= COALESCE((SELECT CAST(value AS UNSIGNED) FROM settings WHERE name = 'min_shared_movies'), 3)
ON DUPLICATE KEY UPDATE shared_count = VALUES(shared_count);
