-- ============================================================
-- Day 116: Water on the map (rivers as lines)
-- Database: wosis_project
-- Table:    ghana_rivers (8 rows: 4 rivers x 2 kinds)
-- File:     data_boundaries/ghana_rivers.geojson
-- Source:   Natural Earth, 1:10m rivers and lake centerlines
--           (public domain), cut to Ghana's 2026 borders
-- ============================================================
--
-- THE IDEA
--   Pit    = a dot    (Point)
--   Region = a fence  (Polygon)
--   River  = a string (LineString): many dots joined in order,
--            but the end never joins the start.
--
-- WHY do we need rivers?
--   Soil near water is often different. Before we can ask "which
--   pits are close to a river?", we need the rivers.
--
-- HOW THE TABLE WAS LOADED (in QGIS, not in SQL)
--   Database > DB Manager > PostGIS > public > Import Layer/File
--   Table: ghana_rivers | Primary key: id | Geometry: geom
--   SRID: 4326 | lowercase names: yes | spatial index: yes


-- ------------------------------------------------------------
-- STEP 1. Health check
-- ------------------------------------------------------------
-- WHY? We check every new layer before we use it.
-- We got: total 8 | missing 0 | broken 0 | wrong_ruler 0
-- ------------------------------------------------------------
SELECT
  COUNT(*)                                      AS total,
  COUNT(*) FILTER (WHERE geom IS NULL)          AS missing,
  COUNT(*) FILTER (WHERE NOT ST_IsValid(geom))  AS broken,
  COUNT(*) FILTER (WHERE ST_SRID(geom) <> 4326) AS wrong_ruler
FROM ghana_rivers;


-- ------------------------------------------------------------
-- STEP 2. What is in the table, and how long is each line?
-- ------------------------------------------------------------
-- HOW to read the code:
--   ST_Length(geom::geography) = length in METRES on the round Earth
--   / 1000                     = turn metres into kilometres
--
-- We got (km):     River   Lake Centerline
--   Mouhoun         410          93     (Black Volta)
--   Nakanbe         434          60     (White Volta)
--   Oti             254         193
--   Volta            96         335
--
-- WHY is every row a MultiLineString?
--   One column holds one kind of shape, so QGIS used the bigger
--   box for all of them, as it did for the regions.
--
-- WHY are these lengths too SHORT?
--   The drawn line is simplified: small bends are cut off.
-- ------------------------------------------------------------
SELECT name,
       kind,
       ST_GeometryType(geom)                                 AS geom_type,
       ROUND((ST_Length(geom::geography) / 1000)::numeric)   AS length_km
FROM ghana_rivers
ORDER BY name, kind;


-- ============================================================
-- WHAT THIS MAP CANNOT TELL US
--   1. It has only 4 big rivers. Small streams, ponds and wet
--      lowlands are missing. No river on this map does not mean
--      no water on the ground.
--   2. A line has no width. "Distance to the river" means
--      distance to the MIDDLE of the river.
--   3. "Lake Centerline" runs down the middle of Lake Volta. A
--      farm on the shore can look far from water. A lake polygon
--      would be better.
--   4. The lines were cut at Ghana's border. Where a river IS the
--      border, pieces just outside are missing, so the line looks
--      broken on the map.
-- ============================================================
