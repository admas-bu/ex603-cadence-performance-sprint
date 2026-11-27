# EX 603 · Unit 7 · Cadence Performance Sprint

**Student:** Admas Kebede
**Teammates:** "Completed individually (async)"

Database: `ex603_music` (PostgreSQL), loaded with the Unit 4 DDL and data plus
`load_data_unit7_scaleup.sql` (3,000,226 plays).

## Results
| Report | Bottleneck | Fix | Before → After |
|---|---|---|---|
| A · Top songs this year | Parallel Seq Scan, no index on user_id | Composite covering index (user_id, played_at) INCLUDE (track_id) | 136.3 ms → 5.7 ms |
| B · Top listeners this month | `DATE(played_at)` was non-SARGable; rewrite then still touched every heap page | Half-open range + covering index on played_at | 194.8 ms → 85.9 ms |
| C · Recent listening (bonus) | Wrong index; scanned everyone's plays backward | Reuses Report A's index (no new index) | 10.1 ms → 0.18 ms |

## Files
- `report_a/`, `report_b/`, `report_c_bonus/`: before plan, fix, after plan
- `indexes.sql`: every index kept, with reasoning
- `schema_recommendation.md`: region schema decision