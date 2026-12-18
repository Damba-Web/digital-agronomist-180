-- Day 108, Step 1: check coordinates before making points
-- Ghana "box": longitude about -3.3 to +1.2, latitude about 4.7 to 11.2
SELECT
    COUNT(*)                                AS layers,
    COUNT(DISTINCT profile_id)              AS profiles,
    COUNT(DISTINCT (longitude, latitude))   AS distinct_locations,
    MIN(longitude) AS min_lon, MAX(longitude) AS max_lon,
    MIN(latitude)  AS min_lat, MAX(latitude)  AS max_lat
FROM wosis_orgc
WHERE country_name = 'Ghana';
-- Result: 1756 layers, 318 profiles, 290 distinct_locations; lon -2.97..0.37; lat 4.94..11.08


-- Day 108, Step 2: profiles that share a location (>1 profile at the same lon/lat)
SELECT
    longitude, latitude,
    COUNT(DISTINCT profile_id)            AS n_profiles,
    STRING_AGG(DISTINCT dataset_id, ', ') AS datasets
FROM wosis_orgc
WHERE country_name = 'Ghana'
GROUP BY longitude, latitude
HAVING COUNT(DISTINCT profile_id) > 1
ORDER BY n_profiles DESC;
-- Result: 21 rows; 12 mixed-dataset (AF-AfSP with WD-WISE or WD-ISIS), 9 AF-AfSP only;
-- 28 extra profiles (1x4 + 5x3 + 15x2); GH-GhaSP shares no location with another dataset.


-- Day 108, Step 3: one row per profile, with a PostGIS point in geom
-- (SRID is 0 here; Day 109 will set 4326 via ST_SetSRID)
DROP TABLE IF EXISTS ghana_profiles;

CREATE TABLE ghana_profiles AS
SELECT DISTINCT
    profile_id, dataset_id, longitude, latitude,
    ST_MakePoint(longitude, latitude) AS geom
FROM wosis_orgc
WHERE country_name = 'Ghana';

SELECT COUNT(*) FROM ghana_profiles;   -- expected 318

SELECT profile_id, dataset_id,
       ST_AsText(geom) AS point,
       ST_SRID(geom)   AS srid
FROM ghana_profiles
LIMIT 5;
-- Result: POINT(longitude latitude); srid = 0 for every row (no ruler yet).