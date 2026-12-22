-- ============================================================
-- Day 109: Tell PostGIS what our numbers mean (set the SRID)
-- Database: wosis_project
-- Data: WoSIS snapshot, December 2023 (Ghana, 318 soil pits)
-- Run first: day_106_enable_postgis.sql, day_108_make_points.sql
-- ============================================================
--
-- THE PROBLEM
--   If I say "the farm is 5 away", you will ask: 5 what?
--   5 steps? 5 kilometres? A number needs a unit.
--   Our soil pits had numbers like (-1.66667, 6.66667),
--   but PostGIS did not know what they were measured in.
--
-- THE FIX
--   Put a label on every point. The label is called an SRID.
--   SRID 0    = "nobody told me what these numbers mean"
--   SRID 4326 = "these are longitude and latitude, in degrees"
--               (the same system GPS uses)


-- ------------------------------------------------------------
-- STEP 1. Put the label on, and add a rule to the column
-- ------------------------------------------------------------
-- WHY a label?
--   Without it, PostGIS cannot work out kilometres, and it cannot
--   compare our pits with a labelled map of Ghana's districts.
--
-- WHY a rule too?
--   A label fixes the pits we have today. A rule also protects us
--   from wrong data tomorrow, like a guard standing at a gate.
--
-- HOW to read the code:
--   ALTER TABLE ghana_profiles   = change how this table is built
--   ALTER COLUMN geom TYPE       = change what this column can hold
--   geometry(Point, 4326)        = the rule: only points, only 4326
--   USING ST_SetSRID(geom, 4326) = put the 4326 label on each old point
--
-- The pits do NOT move. Writing a name on a box does not change
-- what is inside the box.
--
-- DBeaver says "Updated Rows 0". That is normal: we changed the
-- table's design, and DBeaver does not count rows for that.
-- So we must check it ourselves in Step 2.
-- ------------------------------------------------------------
ALTER TABLE ghana_profiles
  ALTER COLUMN geom TYPE geometry(Point, 4326)
  USING ST_SetSRID(geom, 4326);


-- ------------------------------------------------------------
-- STEP 2. Check that it worked
-- ------------------------------------------------------------
-- WHY check?
--   "No error" only means the code ran. It does not prove that
--   the answer is right. So we look with our own eyes.
-- ------------------------------------------------------------

-- Check A: Does every pit have the label?
-- WHY: one pit without a label could spoil a map later.
-- HOW: put pits with the same label in one group, then count them.
-- We got: 4326 | 318   (one group, so all 318 pits have the label)
SELECT ST_SRID(geom), COUNT(*)
FROM ghana_profiles
GROUP BY 1;

-- Check B: Did any pit move?
-- WHY: we wanted to add a label, not change the location.
-- HOW: ST_AsText shows a point as words that we can read.
--      LIMIT 3 shows only 3 rows, enough for a quick look.
-- We got: POINT(-1.66667 6.66667), the same as on Day 108.
SELECT profile_id, ST_AsText(geom)
FROM ghana_profiles
LIMIT 3;

-- Check C: How many pits do we have?
-- WHY: if we know the number before a test, we can tell
--      afterwards whether something was added or lost.
-- We got: 318
SELECT COUNT(*) FROM ghana_profiles;


-- ------------------------------------------------------------
-- STEP 3. Test the guard with fake pits
-- ------------------------------------------------------------
-- WHY test it?
--   You only know a lock works when you try to open the door.
--   So we tried to put wrong things into the table on purpose.
--
-- WHY do these lines start with "--"?
--   The two dashes switch a line off. These pits are not real,
--   so they must never enter the table by accident.
-- ------------------------------------------------------------

-- Test 1: a point with NO label
-- What happened: it was LET IN, and PostGIS gave it the label 4326.
-- WHY: a missing label does not break the rule. PostGIS simply
--      guesses that the point uses the same label as the column.
-- INSERT INTO ghana_profiles (profile_id, geom)
-- VALUES (999999, ST_MakePoint(-1.6, 6.7));

-- Clean up: remove the fake pit from Test 1
-- WHY: a fake pit mixed with real ones gives wrong answers later.
-- BE CAREFUL: WHERE says which row to remove.
--             Without WHERE, every pit in the table is deleted!
-- We got: 1 row deleted, and the count went back to 318.
-- DELETE FROM ghana_profiles WHERE profile_id = 999999;

-- Test 2: a point with a DIFFERENT label (3857, which uses metres)
-- What happened: REFUSED.
--   "Geometry SRID (3857) does not match column SRID (4326)"
-- WHY: metres and degrees must not be mixed in one column.
-- INSERT INTO ghana_profiles (profile_id, geom)
-- VALUES (999998, ST_SetSRID(ST_MakePoint(-1.6, 6.7), 3857));

-- Test 3: a LINE instead of a point
-- What happened: REFUSED.
--   "Geometry type (LineString) does not match column type (Point)"
-- WHY: a soil pit is one spot on the ground. A line is more like
--      a road or a river, so it does not belong in this table.
-- INSERT INTO ghana_profiles (profile_id, geom)
-- VALUES (999997, ST_SetSRID(ST_GeomFromText('LINESTRING(-1.6 6.7, -1.5 6.8)'), 4326));

-- WHAT WE LEARNED
--   Wrong label  -> refused
--   Wrong shape  -> refused
--   No label     -> let in, and labelled 4326 without a warning
--   So the guard is good, but always label your points yourself.


-- ------------------------------------------------------------
-- STEP 4. Measure how far apart two pits are
-- ------------------------------------------------------------
-- WHY two answers?
--   To see that the same two pits give very different numbers
--   when the unit changes.
--
--   in_degrees: "1.96 degrees apart". Correct, but nobody can
--               walk or drive in degrees.
--   in_km:      "216.92 km apart". Now everybody understands.
--
-- HOW to read the code:
--   a and b      = two nicknames for the same table, so we can
--                  hold one pit in each hand and compare them
--   ::geography  = "measure on the round Earth"; answer in metres
--   / 1000       = turn metres into kilometres
--
-- QUICK CHECK: near the equator, 1 degree is about 111 km.
--   1.96 x 111 = about 218 km, close to 216.92, so it makes sense.
-- ------------------------------------------------------------
SELECT ST_Distance(a.geom, b.geom) AS in_degrees,
       ST_Distance(a.geom::geography, b.geom::geography) / 1000 AS in_km
FROM ghana_profiles a, ghana_profiles b
WHERE a.profile_id = 1144539
  AND b.profile_id = 1145226;


-- ============================================================
-- REMEMBER
--   ST_SetSRID    = writes the label.     Numbers stay the same.
--   ST_Transform  = changes the unit.     Numbers change.
--   ::geography   = measures in metres on the round Earth.
-- ============================================================
