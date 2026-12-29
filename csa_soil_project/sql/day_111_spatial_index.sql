-- ============================================================
-- Day 111: Spatial index (help PostgreSQL find places faster)
-- Database: wosis_project
-- Data: WoSIS snapshot, December 2023 (Ghana, 318 soil pits)
-- Run first: day_109_set_srid.sql
-- ============================================================
--
-- THE PROBLEM
--   To find "maize" in a 500-page book, you can read every page,
--   or look at the index at the back and jump to page 212.
--   Without an index, PostgreSQL reads every pit.
--
-- WHY a special index for maps?
--   A normal index puts things in one order: A to Z, 1 to 100.
--   A place has TWO numbers, so there is no single order.
--   A spatial index (GIST) uses boxes inside boxes instead.
--   If a box is far from Accra, every pit inside it is skipped.
--
-- REMEMBER: an index can change the SPEED, never the ANSWER.


-- ------------------------------------------------------------
-- STEP 1. Build the index
-- ------------------------------------------------------------
-- HOW to read the code:
--   IF NOT EXISTS        = do nothing if it is already there
--   ON ghana_profiles    = the table it helps
--   USING GIST (geom)    = the box-style index, on the location column
--
-- "Updated Rows 0" is normal: we built something beside the
-- table. No pit was changed.
-- ------------------------------------------------------------
CREATE INDEX IF NOT EXISTS ghana_profiles_geom_gist
  ON ghana_profiles USING GIST (geom);

-- WHY ANALYZE?
--   PostgreSQL keeps notes about each table and uses them to
--   choose a route. This line refreshes the notes.
ANALYZE ghana_profiles;


-- ------------------------------------------------------------
-- STEP 2. Ask PostgreSQL which road it took
-- ------------------------------------------------------------
-- WHY? The answer looks the same with or without the index,
--      so we cannot tell by looking at the result.
--
-- HOW to read the code:
--   EXPLAIN ANALYZE            = run the query and show the route
--   ST_DWithin(a, b, distance) = is a within this distance of b?
--   -0.19, 5.60                = Accra (longitude first)
--   0.5                        = degrees, about 55 km
--
-- We got: Index Scan
--   318 pits
--     -> 85 inside a SQUARE around Accra (233 never checked)
--     -> 41 inside the real CIRCLE       (44 were in the corners)
-- ------------------------------------------------------------
EXPLAIN ANALYZE
SELECT profile_id
FROM ghana_profiles
WHERE ST_DWithin(geom, ST_SetSRID(ST_MakePoint(-0.19, 5.60), 4326), 0.5);


-- ------------------------------------------------------------
-- STEP 3. Close the index road and compare
-- ------------------------------------------------------------
-- WHY? To prove that the answer stays the same.
--
-- HOW to read the code:
--   SET ... = off  = please avoid this route (only in this session)
--   RESET ...      = put it back to normal. Never forget this!
--
-- We got: Seq Scan (reads every pit)
--   318 pits -> 41 kept, 277 removed. The same 41 as before.
-- ------------------------------------------------------------
SET enable_indexscan = off;
SET enable_bitmapscan = off;

EXPLAIN ANALYZE
SELECT profile_id
FROM ghana_profiles
WHERE ST_DWithin(geom, ST_SetSRID(ST_MakePoint(-0.19, 5.60), 4326), 0.5);

RESET enable_indexscan;
RESET enable_bitmapscan;


-- ============================================================
-- WHAT WE FOUND
--                     Index Scan      Seq Scan
--   Pits kept         41              41         <- same answer
--   Pits measured     85              318        <- index did less checking
--   Time (one run)    34.978 ms       0.602 ms   <- index was NOT faster
--
-- WHY was the index not faster here?
--   The table is tiny. Reading 318 pits is already very quick,
--   and such small times jump around from run to run.
--   So these two times do not prove which one is faster.
--
-- WHY keep the index?
--   It is ready for bigger tables and for joining pits with
--   district maps, where skipping thousands of rows matters.
--
-- LESSON
--   PostgreSQL picks a route from an ESTIMATE, not a promise.
--   It guessed 1 pit; the real number was 41.
-- ============================================================
