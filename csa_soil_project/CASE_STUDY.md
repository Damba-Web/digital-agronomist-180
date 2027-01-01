# GH-GhaSP reports organic carbon 25 to 43 times as high as other source datasets

*Independent learning project, Adam Mustapha Damba, November 2026.*

One dataset in the Ghana soil data reports organic carbon 25 to 43 times as high as the other source datasets, and the cause is not yet confirmed.

## The question
Is the organic carbon in the Ghana WoSIS layers consistent across its source datasets?

## The data
The data consists of 1,756 soil layers from 5 different source datasets across Ghana, sourced from the WoSIS December 2023 snapshot. Clay and sand are missing for about 72% of the layers.

## What I did
I joined the organic carbon, pH, clay and sand tables on layer_id, ran automated quality flags, and generated a cleaning report. The checks found 0 duplicates, 0 impossible values, and 144 unusually high carbon values (above 200 g/kg). All 144 came from GH-GhaSP, which is 15.4% of its 935 layers. I also verified the row count after every join to ensure all 1,756 rows were kept. To compare carbon levels, I used a boxplot on a log scale. I also wrote an alarm that compares each dataset's median with the typical dataset's; it flags only GH-GhaSP for carbon, and nothing for pH, clay or sand.

## What I found
GH-GhaSP has a median organic carbon of 103.4 g/kg, while the other datasets' medians (with at least 10 layers) are between 2.4 and 4.2. The pH data looked normal across all datasets (medians from 4.9 to 5.8). I left out the WD-NWAFU-SCS dataset from the comparison because it only has a single layer.

![Organic carbon by dataset](Figures/day_92_orgc_by_dataset.png)

## What I ruled out
I tested two possible explanations. First, the recorded lab method is identical for the 144 flagged layers and the 791 normal layers within GH-GhaSP. Second, the flagged layers are not shallower (about 48 cm in both groups), and none are labelled as organic surface soil. Therefore, the metadata does not explain the anomaly, and the peat story is weakened.

## What I don't know yet
I don't yet know if GH-GhaSP recorded carbon in a different unit or scale, or if it has recording errors. Until this is resolved, pooled carbon averages for Ghana aren't reliable, and any clay or sand analysis uses only the 28% of layers that have values, none of them from GH-GhaSP.

## Next steps
I will check the GH-GhaSP documentation to confirm the units. If the unit differs, I will convert it and recheck. If it is real, I will analyze the dataset separately. If I cannot resolve it, I will ask the data provider.

## Reproduce it
To reproduce this, you need a local PostgreSQL copy of the WoSIS Ghana tables, a copy of `db_config.example.py` renamed to `db_config.py` with your credentials, and then run `python run_checks.py` from the `csa_soil_project` folder.

## Source and licence
Source: WoSIS (ISRIC). WoSIS data is licensed per row (CC BY and CC BY-NC variants), so attribution is required, and non-commercial limits apply to some rows. No raw data is stored in this repository.

## Findings so far
- Day 101: in the 499 layers with clay and carbon, the pooled Spearman is -0.06 (flat). Within depth groups it is positive: +0.33 (topsoil) and +0.28 (deeper). Depth may mask the pattern.


## Ghana soil sampling clusters in the south: 318 profiles at 290 visible locations
Figure (Day 110). Map of 318 WoSIS soil profiles in Ghana, displayed in QGIS over an OpenStreetMap base map (display EPSG:3857; source data EPSG:4326). The 318 profiles collapse to 290 distinct locations because 21 locations hold 2–4 profiles each. Most dots sit in the south, south-east and south-west of Ghana — including a group near the Côte d'Ivoire border in the Western Region; a small group appears in the Upper East, a single dot appears at Tamale in the north, and the Upper West and middle belt are sparsely sampled. This uneven coverage means that a country-wide organic-carbon average would be weighted heavily towards the south and may not represent the drier northern savanna soils — a sampling bias to keep in mind before any national estimate. The map cannot prove why coverage is uneven: the pattern may reflect survey access, funding, or regional research priorities rather than soil properties, and a point inside the Ghana bounding box is not proof of being inside Ghana's actual border. Data: WoSIS snapshot, December 2023. Background: © OpenStreetMap contributors.

- **Shared and near-duplicate locations:** 318 profiles sit at 290 exact locations; 21 locations hold 2–4 profiles, 12 of them mixing AF-AfSP with WD-WISE or WD-ISIS (consistent with the same pit appearing in more than one compilation; not proven). Some coordinates differ only in rounding (−1.66667 vs −1.666667), so the true number of distinct places is below 290. No GH-GhaSP profile shares a location with another dataset, so a same-pit carbon comparison for GH-GhaSP is not possible here.

## The dataset has almost no pits in northern Ghana

According to the 2026 boundaries, four of Ghana's 16 regions (Upper West, Savannah, Oti and Bono) contain no pits in this dataset, even though they cover 32% of the country's land. The five northern regions together cover 41% of the land but hold only 7% (23 of 318) of the pits, so a simple average of all pits is weighted heavily towards the southern regions. This dataset cannot say whether the four empty regions have been studied elsewhere: CSIR-SARI or universities may hold data not included in WoSIS. It shows only that the WoSIS Ghana extract has no pits there. Boundaries: geoBoundaries, World Bank Official Boundaries (CC BY 4.0).