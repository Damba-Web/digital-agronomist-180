-- ============================================================
-- Week 16: PostGIS foundations (Days 106 to 111 in one file)
-- Database: wosis_project
-- Data: WoSIS snapshot, December 2023 (Ghana)
-- Needs: the table wosis_orgc
-- ============================================================
--
-- WHY one file?
--   Six small files are like a recipe on six scraps of paper.
--   This file is the whole recipe: run it from top to bottom
--   and it builds everything from the start.
--
-- WHY a practice table?
--   It builds ghana_profiles_review. The real table,
--   ghana_profiles, is never touched.


-- ------------------------------------------------------------
-- 1. Turn on PostGIS
-- ------------------------------------------------------------
-- WHY? Without it, PostgreSQL does not understand places.
-- IF NOT EXISTS = do nothing if it is already on.
CREATE EXTENSION IF NOT EXISTS postgis;


-- ------------------------------------------------------------
-- 2. Remove the old practice table
-- ------------------------------------------------------------
-- WHY? So we can run this file again without an error.
-- BE CAREFUL: DROP TABLE deletes the whole table.
--             Check that the name ends in _review.
DROP TABLE IF EXISTS ghana_profiles_review;


-- ------------------------------------------------------------
-- 3. Turn two numbers into one place
-- ------------------------------------------------------------
-- WHY DISTINCT?
--   One soil pit has many layers, so it appears many times.
--   DISTINCT removes the repeated rows: one row for each pit.
--
-- WHY longitude first?
--   ST_MakePoint wants (longitude, latitude). If you swap them,
--   the pit lands in the sea and nobody warns you.
--
-- WHY 4326?
--   It is the label that says "these numbers are degrees".
CREATE TABLE ghana_profiles_review AS
SELECT DISTINCT
    profile_id,
    dataset_id,
    longitude,
    latitude,
    ST_SetSRID(ST_MakePoint(longitude, latitude), 4326) AS geom
FROM wosis_orgc
WHERE country_name = 'Ghana';


-- ------------------------------------------------------------
-- 4. Put a guard on the column
-- ------------------------------------------------------------
-- WHY? The guard refuses a wrong shape or a different label.
-- REMEMBER: a point with NO label is let in and labelled 4326,
--           so always label your points yourself.
ALTER TABLE ghana_profiles_review
  ALTER COLUMN geom TYPE geometry(Point, 4326)
  USING ST_SetSRID(geom, 4326);


-- ------------------------------------------------------------
-- 5. Health check
-- ------------------------------------------------------------
-- WHY? "No error" only means the code ran.
--      It does not mean the data is right.
-- total should be 318. The other four should be 0.
-- We got: 318 | 0 | 0 | 0 | 0
--
-- LIMIT: the box around Ghana is a rectangle. It also covers
--        parts of the neighbouring countries and the sea.
SELECT
  COUNT(*)                                                    AS total,
  COUNT(*) FILTER (WHERE geom IS NULL)                        AS missing,
  COUNT(*) FILTER (WHERE NOT ST_IsValid(geom))                AS broken,
  COUNT(*) FILTER (WHERE ST_SRID(geom) <> 4326)               AS wrong_ruler,
  COUNT(*) FILTER (WHERE ST_X(geom) NOT BETWEEN -3.3 AND 1.3
                      OR ST_Y(geom) NOT BETWEEN 4.7 AND 11.2) AS wrong_place
FROM ghana_profiles_review;


-- ------------------------------------------------------------
-- 6. Build the spatial index
-- ------------------------------------------------------------
-- WHY? Like the index of a book, it helps PostgreSQL skip the
--      places that are far away. It can change the speed,
--      never the answer.
CREATE INDEX ghana_profiles_review_geom_gist
  ON ghana_profiles_review USING GIST (geom);


-- ------------------------------------------------------------
-- 7. How many pits are within 50 km of Accra?
-- ------------------------------------------------------------
-- WHY ::geography?
--   With plain geom, the distance is in DEGREES. 50000 would
--   mean 50000 degrees! ::geography measures in METRES on the
--   round Earth, so 50000 means 50 km.
--
-- We got: 33 pits.
--   On Day 111 we found 41 within 0.5 degrees (about 55 km).
--   A smaller circle cannot hold more pits, so this makes sense.
--
-- NOTE: this query does not use the index from part 6, because
--       that index was built on geom, not on geom::geography.
--       With only 318 pits, this does not matter.
SELECT COUNT(*) AS pits_within_50km_of_accra
FROM ghana_profiles_review
WHERE ST_DWithin(
        geom::geography,
        ST_SetSRID(ST_MakePoint(-0.19, 5.60), 4326)::geography,
        50000
      );


-- ============================================================
-- WHY DOES ALL THIS MATTER ON A FARM?
--   When you say a farm is 5 kilometres down the road, you mean
--   real kilometres. A phone stores a farm's position as numbers,
--   and those numbers need the right measuring unit. With the
--   wrong unit, the map sends you to the wrong place.
-- ============================================================
