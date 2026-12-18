# Day 107: Geometry types and coordinate systems

PostGIS 3.7.0 is enabled in the wosis_project database (Day 106); every geometry should carry an SRID. ST_MakePoint(...) returns a point with SRID 0 (no ruler) unless you set one.

## Vector: exact shapes made of coordinates

- **Point** — one location, no size: a single `(longitude, latitude)` pair. Example: a soil sample. In my project, each of the **318 WoSIS profiles** is one point; its 1,756 layers share that profile's longitude and latitude.
- **Line** — a path with length but no area: a chain of points joined in order. Example: a river. What I can ask of it: how long is it, or how far is this farm from it?
- **Polygon** — an area with a boundary: a chain of points that closes back on its start. Example: a district. What I can ask of it: how large is it, or which district contains this soil sample?

## Raster: a grid of cells

- A grid of cells, each holding one value; no shapes, only squares covering the whole area. Example: a satellite image or a rainfall map. Cell size matters: a 30 m cell can resolve a single field, while a 5 km cell blends many farms into one value. Modelled soil maps such as iSDAsoil are rasters.

## Coordinate reference systems

- **EPSG:4326 (WGS 84)** — geographic CRS in degrees (longitude east–west, latitude north–south); used for storing GPS and WoSIS coordinates. A degree is an angle, not a distance, so distances and areas computed in 4326 are not in metres.
- **EPSG:32630 (UTM 30N)** — projected CRS in metres for most of Ghana; used when measuring distances or areas (`ST_Distance`, `ST_Area`).
UTM zone 30N covers Ghana west of Greenwich; the strip east of 0° (parts of Volta and the Northern regions) technically falls in zone 31N, though projects covering all of Ghana commonly use 30N.
- **SRID** — the EPSG code attached to each geometry; it is the ruler label. Without an SRID, PostGIS cannot safely measure or convert a geometry.
- **Trap** — `ST_MakePoint(longitude, latitude)` takes x (longitude) first and y (latitude) second; swapping them raises no error and puts the point elsewhere. For a northern Ghana profile at latitude 9.4, longitude −1.0, the call is `ST_SetSRID(ST_MakePoint(-1.0, 9.4), 4326)`; the swapped pair `(9.4, -1.0)` would land in the Atlantic off Gabon, not in Ghana.

## My WoSIS data

- 1,756 layers from 318 profiles → about 318 points; to check on Day 108: distinct longitude–latitude pairs. All layers of one profile share the same coordinates.