-- ============================================================
-- Day 113: Ghana's real borders (from dots to fences)
-- Database: wosis_project
-- Table:    ghana_regions (16 regions)
-- File:     data_boundaries/ghana_regions_2026.geojson
-- Source:   geoBoundaries (geoboundaries.org), Ghana ADM1, year 2026
-- Original source and licence:  Original source and licence: World Bank Official Boundaries (WB-GAD), CC BY 4.0
-- ============================================================
--
-- THE PROBLEM
--   On Day 110 we used a simple box to ask "is this pit in Ghana?"
--   But a box is a rectangle and Ghana is not. The box also covers
--   parts of the neighbouring countries and the sea.
--
-- THE FIX
--   Use Ghana's real borders. A border is a POLYGON: many dots
--   joined in order, like a fence that ends where it started.
--
-- HOW THE TABLE WAS LOADED (in QGIS, not in SQL)
--   Database > DB Manager > PostGIS > public > Import Layer/File
--   Table: ghana_regions | Primary key: id | Geometry: geom
--   SRID: 4326 | lowercase names: yes | spatial index: yes
--
-- WHY lowercase names?
--   With shapeName we would have to type "shapeName" in quotes
--   every time. shapename is easier.
--
-- BE CAREFUL WITH TIME
--   These are the 2026 borders. Ghana had 10 regions before 2019
--   and has 16 now. Always write "according to the 2026
--   boundaries". A pit may have had another region name on the
--   day it was dug.


-- ------------------------------------------------------------
-- STEP 1. Health check
-- ------------------------------------------------------------
-- WHY? A bad fence puts pits in the wrong region. So we check
--      the fences before we use them.
-- WHY no wrong_place check? ST_X and ST_Y work only on points.
--
-- We got: total 16 | missing 0 | broken 0 | wrong_ruler 0
-- ------------------------------------------------------------
SELECT
  COUNT(*)                                      AS total,
  COUNT(*) FILTER (WHERE geom IS NULL)          AS missing,
  COUNT(*) FILTER (WHERE NOT ST_IsValid(geom))  AS broken,
  COUNT(*) FILTER (WHERE ST_SRID(geom) <> 4326) AS wrong_ruler
FROM ghana_regions;


-- ------------------------------------------------------------
-- STEP 2. What kind of shape is each region?
-- ------------------------------------------------------------
-- WHY? One column should hold one kind of shape.
--
-- We got: ST_MultiPolygon for the regions, even those with only
--         one piece.
-- WHY? A box made for many mangoes can also hold one mango.
--      QGIS used the bigger box for every region.
-- ------------------------------------------------------------
SELECT shapename, ST_GeometryType(geom) AS geom_type
FROM ghana_regions
ORDER BY shapename;


-- ------------------------------------------------------------
-- STEP 3. How many pieces, and how big?
-- ------------------------------------------------------------
-- HOW to read the code:
--   ST_NumGeometries(geom)   = count the pieces
--   ST_Area(geom::geography) = area in square METRES
--   / 1000000                = turn it into square kilometres
--   ROUND(...::numeric)      = remove the decimals
--
-- We got: 12 regions with 1 piece.
--         Volta 18, Greater Accra 6, Western 2, Central 2.
--         Biggest: Savannah, 35851 km2.
--         Smallest: Greater Accra, 3675 km2.
-- ------------------------------------------------------------
SELECT shapename,
       ST_NumGeometries(geom)                            AS pieces,
       ROUND((ST_Area(geom::geography) / 1000000)::numeric) AS area_km2
FROM ghana_regions
ORDER BY area_km2 DESC;


-- ------------------------------------------------------------
-- STEP 4. Is it TRUE, not only well made?
-- ------------------------------------------------------------
-- WHY? "Broken = 0" means each fence is well made. It does not
--      prove that the fences describe Ghana. So we compare the
--      total area with a number we already know.
--
-- Known area: about 238500 km2.
-- We got:     238649 km2.
-- Difference: about 149 km2, less than 0.1 percent. Very close.
--
-- LIMIT: a good total does not prove that every inside border
--        is right. If one region is too big and its neighbour
--        is too small, the total stays the same.
-- ------------------------------------------------------------
SELECT COUNT(*)                                                   AS n_regions,
       ROUND((SUM(ST_Area(geom::geography)) / 1000000)::numeric) AS total_area_km2
FROM ghana_regions;
