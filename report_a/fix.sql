-- Report A fix: composite covering index
-- I put user_id first because the query matches it exactly, and played_at second
-- because it's a range. That lets the index jump straight to listener 1 and read
-- only their 2025 plays. I included track_id so the query can be answered from the
-- index alone, without going back to the table.
CREATE INDEX IF NOT EXISTS idx_plays_user_played_at
    ON plays (user_id, played_at) INCLUDE (track_id);
ANALYZE plays;

-- The query itself didn't change. The fix is the index.
SELECT s.song_id, s.title, COUNT(*) AS play_count
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
  AND  p.played_at >= '2025-01-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY s.song_id, s.title
ORDER  BY play_count DESC, s.song_id ASC
LIMIT  20;