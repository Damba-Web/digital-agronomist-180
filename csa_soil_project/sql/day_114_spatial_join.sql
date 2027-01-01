-- ============================================================
-- Day 114: Which pit is in which region? (spatial join)
-- Database: wosis_project
-- Tables:   ghana_profiles (318 pits), ghana_regions (16 regions)
-- Data:     WoSIS snapshot, December 2023
-- Borders:  geoBoundaries, Ghana ADM1, year 2026 (CC BY 4.0)
-- ============================================================
--
-- THE PROBLEM
--   A normal join needs a shared key: "same number? match them".
--   Our pits have no region name, and our regions have no pit
--   number. They share no key. They share only the GROUND.
--
-- THE FIX
--   Match them by place: is this dot inside this fence?
--
-- HOW: ST_Contains(A, B) asks "does A contain B?"
--   ST_Contains(region, pit) = does the region contain the pit?
--   The BIG thing goes first. If we swap them, there is no error,
--   only zero matches. A mango cannot contain the basket.


-- ------------------------------------------------------------
-- A. Did we keep every pit, and is any pit outside Ghana?
-- ------------------------------------------------------------
-- WHY LEFT JOIN?
--   The table written first decides who survives. LEFT JOIN keeps
--   every pit, even one that is in no region. With plain JOIN,
--   such a pit would disappear and nobody would notice.
--
-- WHY count rows AND pits?
--   If there are more rows than pits, some pit matched two
--   regions, so two fences overlap.
--
-- REMEMBER: a pit exactly ON a border is not "contained", so it
--   would also show an empty region.
--
-- We got: rows 318 | pits 318 | outside 0
-- So every pit is inside Ghana, according to the 2026 boundaries.
-- ------------------------------------------------------------
SELECT COUNT(*)                                     AS rows_after_join,
       COUNT(DISTINCT p.profile_id)                 AS pits,
       COUNT(*) FILTER (WHERE r.shapename IS NULL)  AS outside_ghana
FROM ghana_profiles p
LEFT JOIN ghana_regions r
  ON ST_Contains(r.geom, p.geom);


-- ------------------------------------------------------------
-- B. How many pits are in each region? (starting from PITS)
-- ------------------------------------------------------------
-- We got: only 12 rows, but Ghana has 16 regions!
--   Top three: Ashanti 84, Eastern 75, Western 40.
--
-- WHY only 12? We started from the pits. A region with no pits
--   has nobody to speak for it, so it is missing from the list.
-- ------------------------------------------------------------
SELECT r.shapename, COUNT(*) AS n_pits
FROM ghana_profiles p
LEFT JOIN ghana_regions r
  ON ST_Contains(r.geom, p.geom)
GROUP BY r.shapename
ORDER BY n_pits DESC;


-- ------------------------------------------------------------
-- C. The same question, starting from REGIONS
-- ------------------------------------------------------------
-- WHY? So that the empty regions stay in the list.
--
-- WHY COUNT(p.profile_id) and not COUNT(*)?
--   An empty region still gets one row, with no pit in it.
--   COUNT(*) counts rows, so it would say 1.
--   COUNT(p.profile_id) counts pits, so it says 0.
--   Do not count an empty chair as a person.
--
-- We got 16 rows. Four regions have NO pits:
--   Savannah, Upper West, Bono, Oti.
-- ------------------------------------------------------------
SELECT r.shapename,
       COUNT(p.profile_id)                                  AS n_pits,
       ROUND((ST_Area(r.geom::geography) / 1000000)::numeric) AS area_km2
FROM ghana_regions r
LEFT JOIN ghana_profiles p
  ON ST_Contains(r.geom, p.geom)
GROUP BY r.shapename, r.geom
ORDER BY n_pits;


-- ============================================================
-- WHAT WE FOUND
--   1. The four empty regions cover about 32% of Ghana's land.
--      Savannah is the biggest region in Ghana and has no pits.
--   2. The five northern regions (Upper East, North East,
--      Northern, Savannah, Upper West) cover about 41% of the
--      land but have only 23 of the 318 pits, about 7%.
--
-- WHAT WE CANNOT SAY
--   "Nobody has studied these soils." We can only say that THIS
--   table (WoSIS pits with organic carbon) has no pits there.
--   Other data may exist somewhere else.
-- ============================================================
