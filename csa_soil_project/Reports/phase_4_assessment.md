# Phase 4 Assessment (Day 105)

Closed-book answers, written in my own words on 16 December 2026, then corrected after review.
Data: WoSIS snapshot, December 2023 (ISRIC), DOI: https://doi.org/10.17027/isric-wdc-rgkv-d111
Result: passed, 5 of 5.

## 1. What does pandas do?
Pandas is Python's spreadsheet toolkit: it takes rows and columns out of a database and puts them into a table (a DataFrame) that I can filter, group, merge and summarise. It matters because it lets me ask a question of all 1,756 soil layers in one line instead of scrolling through raw database output.

In my project, pandas showed me something the raw rows could not: grouping by `dataset_id` gave GH-GhaSP a median organic carbon of 103.4 g/kg against 4.0 g/kg in the other datasets. Splitting the 499 layers that have clay by depth showed a positive clay–carbon association (Spearman +0.33 in topsoil, +0.28 in deeper layers) that the pooled number (−0.06) hid.

One trap: `.size()` counts every row including missing values, while `.count()` counts only real values. GH-GhaSP has 935 rows but 0 clay values, so a size check looks fine while a count check shows there is nothing to compute a median from. Another trap: `df.size` gives rows × columns, not the number of rows; `len(df)` is the row count.

## 2. How does Python connect to SQL?
Python connects to SQL through a small bridge file: `db_config.py` holds the connection settings, and its `run_query()` function sends a SQL string to PostgreSQL and returns the result as a pandas DataFrame. Under the hood, a driver library opens the connection and pandas reads the result. It matters because the data stays in the database instead of being exported by hand, and every query can be rerun, so results are reproducible.

In my project, `build_flat()` in `agronomic_functions.py` calls `run_query()` to pull the organic carbon, pH, clay and sand tables for Ghana and join them on `layer_id`. My Day 105 notebook uses `run_query()` to fetch `layer_id`, `dataset_id`, `upper_depth`, `lower_depth`, `latitude` and `longitude`, merges them onto the flat table, and checks that the row count stays 1,756.

The main trap is credentials: `db_config.py` contains the database password and must never reach GitHub. It is in `.gitignore`, and only `db_config.example.py` is committed. A second trap is that a bad join silently changes the row count, or creates duplicate columns (`profile_id_x`, `profile_id_y`), which is why the guard in `build_flat`, the printed `shape` and the column check after each merge exist.

## 3. How do you clean agricultural data?
In my project, "clean" means flag, don't delete: keep all 1,756 layers, add quality columns, and let the reader see the problems instead of hiding them. It matters because agricultural data often has impossible values, hidden placeholders and whole datasets on different scales, and a silently deleted row cannot be traced later.

My `quality_flags()` function adds hard flags for impossible values (pH outside 0–14, clay or sand outside 0–100, clay + sand over 100, negative organic carbon) and a soft flag for unusual values (`flag_oc_high`, above 200 g/kg). All five hard flags caught 0 layers; the soft flag caught 144, all in GH-GhaSP. Hard flags catch the impossible; soft flags catch the unusual (a pH soft flag for values outside about 3–10 would be a useful addition). My cleaning report (`Reports/day_89_cleaning_report.csv`) also records 0 duplicate rows and 0 duplicate `layer_id`, missing pH (14), clay (1,257, about 72%) and sand (1,256, about 72%), and the dataset alarm, which flags GH-GhaSP for checking the units in its documentation.

Traps: `date` stores unknown dates as the text `????-??-??`, so `.isna()` does not catch them; `organic_surface` is `False` for all 1,756 layers, so it looks usable but cannot separate organic layers; `region` is "Western Africa" for every layer. Deleting the 144 high-carbon layers would be a mistake, because their cause is unconfirmed: a unit or recording problem is possible, but real high-carbon soils cannot be ruled out, so flagging keeps them visible and lets the reader decide.

## 4. How do you interpret charts scientifically?
A chart is evidence, not a conclusion. I read it by climbing the evidence ladder: state only what the dots or bars show (observation), then say what it may mean with safe words (interpretation), and never jump to a causal claim. It matters because the same numbers can give different pictures depending on bins, ruler or colour, so the reader needs a caption that states scope, pattern with numbers, agricultural meaning and limits.

My clay scatter (`Figures/soc_vs_clay.png`) is the clearest case: the pooled Spearman for 499 layers is −0.06, which looks flat, but splitting by depth gives +0.33 in topsoil (n = 179) and +0.28 in deeper layers (n = 320). This may be because, in AF-AfSP, deeper layers have more clay (median 35.6% against 20.0%) and less carbon (2.60 against 8.05 g/kg), so depth shifts both groups. For the dataset boxplot (`Figures/soc_boxplot.png`), the caption gives the reading rule: dots are layers more than 1.5 × IQR beyond the box, so a dot means "check this layer", not "error", and the shares of dots (10.5%, 6.7%, 15.8%, 11.4%) come from code, not by eye.

Traps on the design side: name a log or linear ruler on the axis; one colour must mean one thing across the page (green and purple for depth in panel 4, blue and orange for the groups elsewhere); never drop a group silently (WD-NWAFU-SCS, n = 1, is named as excluded). On the wording side: no shows, proves, drives, strong or real, and numbers always come from printed output, not adjectives.

## 5. Why can't fake data support serious conclusions?
Invented (simulated) data is a teaching and testing tool: I build it, so I already know the answer and can check that a function or chart behaves correctly. It cannot support conclusions about real soils, because I chose the numbers that produce the pattern. For example, the 10-plot table on Day 101 showed how one odd dot (clay 18 %, SOC 14.0) pulls Pearson (0.69) below Spearman (0.78), and the 12-layer boxplot on Day 102 taught the 1.5 × IQR dot rule.

Real data revealed things nobody would have invented: GH-GhaSP's median organic carbon of 103.4 g/kg against 4.0 g/kg in the other datasets (25 to 43 times higher than the datasets with at least 10 layers), with 144 layers above 200 g/kg, all in GH-GhaSP, and the cause still unconfirmed; `organic_surface` is `False` for all 1,756 layers; `date` contains text like `????-??-??`; `region` is "Western Africa" for every layer; the 1,756 layers come from 318 profiles; and clay and sand are missing for about 72% of layers.

The limit cuts both ways: invented data cannot prove anything about Ghana soils, but real data is not automatically trustworthy either. GH-GhaSP is real data behaving in a way that remains unexplained, which is why my project flags, does not delete, and reports the 144 layers as a warning rather than a fact.

## Notes from the review
- Strength: structure and reasoning in every answer.
- To improve: details of numbers. Match each number to its group, use "may be because" when speaking too, and only quote a number I can point to in printed output.
