-- EX 603 · Unit 7 · Cadence Performance Sprint
-- Every index I'm keeping on plays, besides plays_pkey from the DDL.
-- The two start with different columns, so neither one can do the other's job.

-- Jumps straight to one listener's plays in time order without touching the table; used by Reports A and C.
CREATE INDEX IF NOT EXISTS idx_plays_user_played_at
    ON plays (user_id, played_at) INCLUDE (track_id);

-- Reads one time window across all listeners without touching the table; used by Report B, replaces idx_plays_played_at.
CREATE INDEX IF NOT EXISTS idx_plays_played_at_covering
    ON plays (played_at) INCLUDE (user_id, play_duration_seconds);