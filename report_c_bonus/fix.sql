-- Report C fix: reuse Report A's covering index
-- Before, Postgres used idx_plays_played_at and walked backward through everyone's
-- plays, checking each one for user 1. It threw away about 7,500 rows to find 50.
-- The index I built for Report A, idx_plays_user_played_at, already has every
-- column this query needs from plays: user_id, played_at, and track_id. Since it's
-- sorted by user_id and then played_at, Postgres can jump straight to listener 1,
-- read their plays backward from the newest, and stop after 50 rows without
-- touching the table.

-- The query itself didn't change.
SELECT p.played_at, s.title
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
ORDER  BY p.played_at DESC
LIMIT  50;