-- Report B fix: query rewrite + covering index
--
-- Part 1: the rewrite.
-- The original query wrapped played_at in DATE(), so Postgres couldn't use
-- idx_plays_played_at and had to guess how many rows would match. It guessed
-- about 18,750 when the real number was about 123,000. I replaced it with a
-- half-open range on the raw column, which returns the same rows (all of
-- December 1-31) but lets the index be used.
--
-- Part 2: the covering index.
-- The rewrite alone actually made it slower (194.8 ms -> 279.4 ms). The index
-- found December's rows fast, but those rows are spread across almost every page
-- of the table, so it still read about 22,000 pages. I replaced the original
-- index with a covering version that also stores user_id and
-- play_duration_seconds, so the query never has to touch the table.
-- I dropped the old index so I'm not keeping two indexes on played_at.

CREATE INDEX IF NOT EXISTS idx_plays_played_at_covering
    ON plays (played_at) INCLUDE (user_id, play_duration_seconds);
DROP INDEX IF EXISTS idx_plays_played_at;
ANALYZE plays;

-- The rewritten query
SELECT a.account_id, a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM   accounts a
JOIN   plays p ON p.user_id = a.account_id
WHERE  p.played_at >= '2025-12-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY a.account_id, a.name
ORDER  BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT  20;