-- ============================================================
-- Day 115: Soil carbon by region (a school report for regions)
-- Database: wosis_project
-- Tables:   wosis_orgc (layers), ghana_profiles (pits),
--           ghana_regions (regions)
-- Data:     WoSIS snapshot, December 2023
-- Borders:  geoBoundaries, Ghana ADM1, year 2026 (CC BY 4.0)
-- ============================================================
--
-- THE IDEA
--   To get a class average, you must know which class each pupil
--   is in. Here:  layer -> pit -> region -> average carbon.
--   So we join TWICE: first by number, then by place.
--
-- TWO TRAPS
--   1. An average without its "n" can fool people. Ahafo has
--      1 pit and 3 layers. That cannot describe a whole region.
--   2. Who did the measuring? If one market scale shows too much,
--      the village that uses it only LOOKS like the best producer.
--      Our strange scale is GH-GhaSP: its carbon values are 25 to
--      43 times as high as the other datasets, and we do not know
--      why yet.


-- ------------------------------------------------------------
-- STEP 1. The guard: did the joins lose or repeat any layer?
-- ------------------------------------------------------------
-- WHY? Fewer rows = a join lost data.
--      More rows  = a join repeated data.
-- We got: 1756, the same as the number of carbon layers.
-- ------------------------------------------------------------
SELECT SUM(layers) AS total_layers
FROM (
  SELECT COUNT(*) AS layers
  FROM wosis_orgc o
  JOIN ghana_profiles p ON o.profile_id = p.profile_id
  JOIN ghana_regions  r ON ST_Contains(r.geom, p.geom)
  WHERE o.country_name = 'Ghana'
  GROUP BY r.shapename
) x;


-- ------------------------------------------------------------
-- STEP 2. Carbon by region, with and without GH-GhaSP
-- ------------------------------------------------------------
-- WHY two versions side by side?
--   To see what the strange scale does to each region.
--
-- HOW to read the code:
--   AVG(...)                      = the mean
--   FILTER (WHERE ... <> 'X')     = leave out dataset X
--   PERCENTILE_CONT(0.5) ...      = the median: put the values in
--                                   order, take the middle one
--   COUNT(DISTINCT p.profile_id)  = pits; COUNT(*) = layers
-- ------------------------------------------------------------
SELECT r.shapename,
       COUNT(DISTINCT p.profile_id)                            AS pits,
       COUNT(*)                                                AS layers,
       ROUND(AVG(o.value_avg)::numeric, 1)                     AS mean_all,
       ROUND(AVG(o.value_avg) FILTER
            (WHERE o.dataset_id <> 'GH-GhaSP')::numeric, 1)    AS mean_without,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY o.value_avg) FILTER
            (WHERE o.dataset_id <> 'GH-GhaSP'))::numeric, 1)   AS median_without,
       COUNT(*) FILTER (WHERE o.dataset_id <> 'GH-GhaSP')      AS layers_without
FROM wosis_orgc o
JOIN ghana_profiles p ON o.profile_id = p.profile_id   -- by number
JOIN ghana_regions  r ON ST_Contains(r.geom, p.geom)   -- by place
WHERE o.country_name = 'Ghana'
GROUP BY r.shapename
ORDER BY mean_all DESC;


-- ============================================================
-- WHAT WE FOUND (g/kg)
--                   with all data   without GH-GhaSP
--   Central             125.4             6.4
--   Eastern              93.4             8.1
--   Ashanti              84.9             6.8
--   Western North        19.2            19.2   (no GH-GhaSP pits)
--
--   Central falls from 1st place to 6th. Without GH-GhaSP it has
--   only 5 layers left, from 1 pit.
--   Seven regions do not change, because GH-GhaSP has no pits
--   there.
--
-- SO: the first ranking mostly shows WHERE GH-GhaSP worked, not
--     where the soil is rich.
--
-- WHAT WE CANNOT SAY
--   1. That Western North has the richest soil. The layers come
--      from different depths, and we have not compared like with
--      like yet.
--   2. That GH-GhaSP is wrong. We only know that it is different.
--   3. Anything about Savannah, Upper West, Bono and Oti. They
--      have no pits, so they are not in this table.
--
-- NOT DONE YET: average pH and clay by region. Clay is missing
--   for about 72 percent of the layers, so it needs its own "n".
-- ============================================================
