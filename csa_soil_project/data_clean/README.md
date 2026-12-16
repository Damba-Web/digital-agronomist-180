# Cleaned dataset: wosis_ghana_clean.csv

**Source:** WoSIS snapshot, December 2023 (ISRIC), DOI: https://doi.org/10.17027/isric-wdc-rgkv-d111  
**Made by:** `notebooks/day_105_clean_dataset.ipynb` (`build_flat` + `quality_flags`)  
**Rows:** 1,756 soil layers from 318 profiles (one row per layer). **Columns:** 17.

## What "cleaned" means here

- **Joined:** `build_flat("orgc", ["ph", "clay", "sand"])` gives one row per layer (`profile_id`, `layer_id`, `orgc`, `ph`, `clay`, `sand`). Metadata (`dataset_id`, `upper_depth`, `lower_depth`, `latitude`, `longitude`) was left-merged on `layer_id`. Row count stayed 1,756 after the merge, and a guard asserts that no `_x`/`_y` duplicate columns appear.
- **Flagged, not deleted:** `quality_flags` added six True/False columns. Counts of True:
  - `flag_ph` = 0
  - `flag_clay` = 0
  - `flag_clay_sand` = 0
  - `flag_sand` = 0
  - `flag_oc_neg` = 0
  - `flag_oc_high` = 144 (all in GH-GhaSP, all above 200 g/kg)
- **Not changed:** no values edited, no rows removed. All 1,756 layers are kept.

## Known limits (read before using)

- **GH-GhaSP carbon gap:** GH-GhaSP median organic carbon is 103.4 g/kg vs 4.0 g/kg in the other datasets (25–43× higher for datasets with ≥10 layers). The peat and lab-method explanations were tested and not supported; the cause (unit or recording problem vs real soils) remains **unconfirmed**.
- **Missing clay and sand:** clay missing for 1,257 of 1,756 layers (~72%), sand missing for 1,256 (~72%). **None of GH-GhaSP's 935 layers has clay or sand.**
- **`organic_surface`, dates, region:** `organic_surface` is `False` for all 1,756 layers (so it cannot separate organic layers here). `date` contains text placeholders like `????-??-??` for unknown dates (so `.isna()` does not catch them). `region` is `"Western Africa"` for every layer (useless for grouping).
- **Not independent sites:** the 1,756 layers come from 318 profiles, so layers from the same profile are not independent observations. Do not treat 1,756 as 1,756 sites.