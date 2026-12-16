# Exploratory Statistics Report: Ghana Soil Data

## Dataset description
One row in this table represents a single soil layer from the WoSIS database. The dataset contains 1,756 layers from 5 different source datasets across Ghana. The data is split into two groups for comparison: GH-GhaSP (935 layers) and the other datasets combined (821 layers). Missing data is a major feature: clay and sand are missing for roughly 72% of the layers, while pH is missing for only 14 layers.

## Summary statistics

| Group | n (layers) | Median (g/kg) | IQR (g/kg) |
| :--- | :--- | :--- | :--- |
| GH-GhaSP | 935 | 103.4 | 89.3 |
| Other datasets | 821 | 4.0 | 6.4 |

The median organic carbon was 103.4 g/kg in GH-GhaSP (IQR = 89.3 g/kg, n = 935 layers) and 4.0 g/kg in the other datasets (IQR = 6.4 g/kg, n = 821 layers). In the other datasets, the mean (7.8 g/kg) is nearly double the median (4.0 g/kg), suggesting that a few extreme high values pull the mean up, which is why the median and IQR better describe the typical layer.

## Key patterns
*   **The GH-GhaSP gap:** The median organic carbon in GH-GhaSP (103.4 g/kg) is 25 to 43 times as high as the medians of the other datasets that have at least 10 layers (2.4 to 4.2 g/kg).
*   **Carbon and depth:** In the other datasets, carbon shows a strong negative association with depth (Spearman r = -0.78, n = 821). However, inside GH-GhaSP, carbon shows almost no association with depth (Spearman r = -0.05, n = 935), making this behave unlike what is usual for soil carbon.
*   **pH and carbon:** In the other datasets (excluding GH-GhaSP), pH shows a weak negative association with organic carbon (Spearman r = -0.26, n = 807). When testing this link by holding depth constant (topsoil < 20 cm), the association remained similar (Spearman r = -0.28, n = 347), suggesting depth does not explain this specific link.

## Cautions
Correlation does not prove causation. The link between pH and carbon may be influenced by hidden factors such as land use or climate zone. Furthermore, pooled numbers can hide a pattern inside groups: the overall Spearman correlation between carbon and depth appeared flat (r = -0.10) when pooling all datasets, but separating the groups revealed the strong negative link (r = -0.78) in the other datasets. This shows how pooling datasets with different scales can hide a true trend.

## Limitations
First, the cause of the GH-GhaSP anomaly is not fully confirmed: the peat soil and lab method explanations were tested and not supported (same depth and method), leaving a unit or recording problem as the leading, unconfirmed hypothesis. Second, the table cannot measure microbial decomposition rates or temperature, limiting our ability to test the mechanism behind the pH-carbon link. Finally, the high percentage of missing clay and sand values (~72%) means that any analysis of those columns uses only a small subset of the layers, and none of those come from GH-GhaSP.