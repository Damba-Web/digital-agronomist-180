| Day 97 | Said the range tells you "one plot is odd" | A range only says the extremes are far apart; look at the values or use IQR | Never quote a range alone |
| Day 97 | Report said "25 to 43 times as high as the other datasets" with no scope | State the n >= 10 sieve and the numbers (2.4 to 4.2); a group of one cannot set a range | Add scope to every comparison |
| Day 97 | Listed peat and lab method as open causes after testing them; used "Simpson's Paradox" for a hidden (not reversed) trend | Report tested explanations as tested; do not borrow a term unless it fits exactly | Re-read the report against the case study |
| Day 97 | "normal", "showing", "real", "true" slipped back in (4th time) | Scan for shows, proves, drives, normal, real, true before sending | Make this scan the last step of every report |
| Day 98 | Q3: did not name which pair to report; Q5: dropped the number, group and scope | Mean/SD or median/IQR must be named; every Rung 1 sentence needs number, comparison and scope | Use the template: group, number, comparison, n, scope |
| Day 98 | Teach-back left out negative correlation; check question mixed "hidden factor" with "wrong direction" | Correlation includes one-up-one-down; name which of the 3 reasons applies | Teach all three reasons: hidden factor, wrong direction, chance |
| Day 98 | Skipped the written prediction (twice) | Predict first, then answer | Start every answer with "Prediction:" |
| Day 99 | Predicted bins=12 would show the cluster's shape; it gave only 2 bars (14 and 4) | Outliers stretch the range, so equal bins get too wide for the main group; fit my own edges | Choose bin width for the main group, try more than one setting |
| Day 99 | Said one hump in the all-layers chart; there were two (the second is GH-GhaSP) | Two groups mixed in one histogram can look like two humps | Check by group before trusting a pooled picture |
| Day 99 | Wrote "normal plots" for layers from the other datasets | A plot is a field, a layer is a row; "normal" is a judgement word | Say "layers from the other datasets" |
| Day 100 | Predicted GH-GhaSP's layers would sit in the middle depth bands, using the depth of the flagged layers only | A subset (144 flagged layers) is not the whole group (935); match the group in the evidence to the group in the question | Check which group a number describes before predicting |
| Day 100 | Said GH-GhaSP's organic_surface flag "pushes against" peat | The flag is False for every layer in every dataset; it may be unfilled, and absence of a flag is not evidence of absence | Call it a weak clue and note it as a limitation |
| Day 100 | Predicted no region column; there is one (but it holds one value) | Read the printed column list before predicting what a table contains | List the columns first |
| Day 100 | Wrote "normal soil carbon" again | Say "carbon in the other datasets" | Judgement-word scan before sending |
| 101 | Wrote "modest", "because" and "effect of depth" in a caption | Judgement word with no yardstick; cause stated for an untested idea; causal word | Use numbers; "may be because"; "role of depth" |
| 101 | Predicted a hidden trend in AF-AfSP, the biggest group | A group that is 81% of the data sets the pooled number | Check group sizes first |
| 102 | Explained a tall box by the number of layers | Box height depends on spread, not n | Compare IQRs |
| 102 | Read the median as the top of the box | Box = Q1 to Q3; the median is the line inside | Name the parts |
| 102 | Judged "highest share of dots" by how long the column looked | Share = dots / n | Compute it |
| 102 | Dot-count code gave 93% outliers | (your one-line answer here: what was wrong in your first loop) | Compare code with the picture; print pieces on a small group |
| 102 | Chart title said n=1756 but boxes held 1755 | One layer left out silently | Build the title from the plotted data; say what is left out |
| 102/103 | Pasted old predictions; left out printed numbers | Habit slip | Write new predictions; send the outputs with them |
| 103 | Same colours with two meanings on one page | Orange = GH-GhaSP in panels 1 and 5, orange = deeper in panel 4 | One colour, one meaning |
| Power BI | Total row summed medians (113.20) | Σ column is summed by default; medians do not add | Turn off Totals |
- Used "about" and gave only part of the numbers (Figure 2). Fix: exact printed values for every group shown.
- Stated a mechanism as fact ("the pooled value hides this because"). Fix: "may hide this because", and keep the scope (AF-GhaSP).
- Merge created profile_id_x and profile_id_y because both tables had profile_id. The shape check still passed. Fix: before a merge, only the key may be shared; after a merge, check column names for _x/_y and use an assert.
Misspelled EXTENSION as EXTENTION, and sent predictions without noticing the output disagreed. Fix: read the result panel after each line; compare output with prediction before moving on.
- Predicted exactly 318 locations without naming what could break it; there were 290. Fix: for every prediction, name at least one reason it could be wrong (fewer if profiles share coordinates, more if a profile has inconsistent coordinates).

- Assumed (from the earlier description) that a typed geometry column refuses SRID 0. It does not — PostGIS fills in the column SRID for "unknown" (SRID 0), and refuses only a conflicting SRID (e.g. 3857) or a wrong shape (LineString). Fix: test a guard against the real database; don't trust a description of it.
- Test row (profile_id 999999) was inserted and had to be deleted. Fix: after every "guard test" that inserts a fake row, delete it by profile_id immediately and re-check COUNT(*).
- Predicted Seq Scan because the table is small; PostgreSQL chose Index Scan. Fix: think about **rows needed** and **cost per check**, not only table size. ST_DWithin is expensive per row, so skipping 233 pits was worth it to the planner — even though at 318 rows the measured time shows no gain. A plan choice is based on an estimate; the estimate can be wrong. Test, then decide.
- Expected Polygon because the 2021 file was Polygon. The table was MultiPolygon, because QGIS uses one shape type for the whole column. Fix: check the loaded table, not the notes about another file.
- Said North East had no pits and missed Bono, because I judged from the map. Fix: use the map to get the question, and a count to get the answer. (Day 110 map at zoom 1:3,887,231 can hide small dots.)