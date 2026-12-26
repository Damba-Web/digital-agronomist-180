-- ============================================================
-- Day 110: Health check for our spatial table
-- Database: wosis_project
-- Data: WoSIS snapshot, December 2023 (Ghana, 318 soil pits)
-- Run first: day_109_set_srid.sql
-- ============================================================
--
-- THE PROBLEM
--   A doctor does not say "you are healthy" after one test.
--   A normal temperature does not prove your heart is fine.
--   A spatial table is the same: each check finds ONE kind of
--   problem and misses the others.
--
-- THE FOUR QUESTIONS
--   1. MISSING?      Does every pit have a location?
--   2. BROKEN?       Is the shape properly made?
--   3. WRONG RULER?  Is every SRID 4326?
--   4. WRONG PLACE?  Is every pit really in Ghana?


-- ------------------------------------------------------------
-- STEP 1. Check the real pits
-- ------------------------------------------------------------
-- WHY count the bad ones?
--   Because 0 is easy to read. Anything else means "stop and look".
--
-- HOW to read the code:
--   COUNT(*)                = count every pit
--   FILTER (WHERE ...)      = count only the pits that match,
--                             like counting only the rotten mangoes
--   geom IS NULL            = this pit has no location
--   NOT ST_IsValid(geom)    = this shape is badly made
--   ST_SRID(geom) <> 4326   = this pit has the wrong label
--   ST_X / ST_Y             = longitude / latitude
--
-- WHY OR, and not AND, in the last check?
--   If only ONE of the two numbers is wrong, the pit is already
--   in the wrong place. OR catches that. AND would miss it.
--
-- BE CAREFUL: "valid" means well made. It does not mean true.
--   A pit in the middle of the sea is still a valid point.
--
-- We got: total 318 | missing 0 | broken 0 | wrong_ruler 0 | wrong_place 0
-- ------------------------------------------------------------
SELECT
  COUNT(*)                                                    AS total,
  COUNT(*) FILTER (WHERE geom IS NULL)                        AS missing,
  COUNT(*) FILTER (WHERE NOT ST_IsValid(geom))                AS broken,
  COUNT(*) FILTER (WHERE ST_SRID(geom) <> 4326)               AS wrong_ruler,
  COUNT(*) FILTER (WHERE ST_X(geom) NOT BETWEEN -3.3 AND 1.3
                      OR ST_Y(geom) NOT BETWEEN 4.7 AND 11.2) AS wrong_place
FROM ghana_profiles;


-- ------------------------------------------------------------
-- STEP 2. Does the alarm really ring?
-- ------------------------------------------------------------
-- WHY test it?
--   A quiet smoke alarm can mean "no fire" or "dead battery".
--   Four zeros look the same either way. So we make a little
--   smoke on purpose, using five fake pits.
--
-- WHY use WITH?
--   It makes a temporary list, like writing on a whiteboard.
--   When the query ends, the list is gone. The real table is
--   never touched, so there is nothing to clean up.
--
-- We got: total 5 | missing 1 | broken 0 | wrong_ruler 1 | wrong_place 2
--
-- With AND instead of OR, wrong_place was only 1:
--   pit 5 escaped, because its latitude is fine and only its
--   longitude is wrong.
-- ------------------------------------------------------------
WITH test_pits (pit, geom) AS (
  VALUES
    (1, ST_SetSRID(ST_MakePoint(-1.6, 6.7), 4326)),  -- healthy
    (2, NULL::geometry),                             -- no location
    (3, ST_SetSRID(ST_MakePoint(-1.6, 6.7), 3857)),  -- wrong label
    (4, ST_SetSRID(ST_MakePoint(6.7, -1.6), 4326)),  -- numbers swapped
    (5, ST_SetSRID(ST_MakePoint(-16, 6.7), 4326))    -- typing mistake: -16, not -1.6
)
SELECT
  COUNT(*)                                                    AS total,
  COUNT(*) FILTER (WHERE geom IS NULL)                        AS missing,
  COUNT(*) FILTER (WHERE NOT ST_IsValid(geom))                AS broken,
  COUNT(*) FILTER (WHERE ST_SRID(geom) <> 4326)               AS wrong_ruler,
  COUNT(*) FILTER (WHERE ST_X(geom) NOT BETWEEN -3.3 AND 1.3
                      OR ST_Y(geom) NOT BETWEEN 4.7 AND 11.2) AS wrong_place
FROM test_pits;


-- ============================================================
-- WHAT THIS CHECK CANNOT TELL US
--   1. The box is a rectangle, but Ghana is not. It also covers
--      parts of Togo, Burkina Faso, Cote d'Ivoire and the sea.
--      Real proof needs Ghana's border as a polygon.
--   2. We never saw the "broken" alarm ring, because one dot
--      cannot cross itself. We must test it with a polygon.
--   3. A pit with no location is counted only as "missing".
--      The other checks cannot judge it. An empty chair cannot
--      fail an exam.
-- ============================================================
