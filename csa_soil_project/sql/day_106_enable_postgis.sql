-- Day 106: enable PostGIS in the wosis_project database (run once per database)
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT PostGIS_Version();          -- 3.7 USE_GEOS=1 USE_PROJ=1 USE_STATS=1
SELECT extname, extversion FROM pg_extension;   -- plpgsql 1.0, postgis 3.7.0