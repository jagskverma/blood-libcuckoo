# Exploratory trials

These files document the selection of the four-key probe. The release comparison uses a separate sweep. The host was busy and CPU demand sometimes changed inside a group. Avoid strong claims from small differences. The files ending in .source are exact Blood sources outside the package import path.

- first.csv contains the first eight native scenarios from the early version of the growth sweep. Kind 0 used first.source, kind 1 used C++ and kind 2 used prior/table.blood. The sweep stopped after these scenarios to test probe changes. It used the same driver and group order as comparison/growth.sh.
- probe.csv uses three Blood versions, 512 shards and four workers. Kind 1 uses first.source. Kind 2 uses local.source with the slice selection moved into the probe loop. Kind 0 uses mask.source with the same local slice selection, a four-key comparison mask and direct return of the value written. The product adds comments to that version. These two last changes were tested together.
- The last field is 5 for two doublings during prefill and 3 for presized. The harness runs a warm-up and all six orders. To rerun, copy each source in turn as table.blood into the isolated comparison package described in the Makefile, build lab.main with the same adapter and use the indicated scenario as the command-line kind for each binary. The field called kind in the recorded CSV identifies the variant. Exclude round zero.
- first-load.csv and load.csv record the load checks. The warm-up and measured seed sets overlap the main sweep. Scenarios 7, 10 and 12 of the release sweep use different seeds.

## Split cost

The pre-split folder preserves the first full pass with mask.source. Its paired pause check showed a 67% higher median triggering-call latency than the previous Blood build. The final code copies each bucket's four positions and splits its occupancy bits together. bulk.csv is a short exploratory check of that code, with the same columns and kind labels as results/pauses.csv. The subsequent release sweep repeats the comparisons. The release measurements are in the parent results directory.
