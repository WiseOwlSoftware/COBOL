## 2026-11-28 - grouping is by cost, not one group per source file (corrects item 2)

Owner correction to PB6357 item 2, 2026-11-28: grouping is NOT one group per source file. A group may span several
source files; the goal is "whatever best gets the work done at lowest cost".

The rule:

- The hard invariants stay. Notes that share a site file are always in the SAME group (never two in-flight groups on
  one file), and `make_dispatch_specs.py` refuses overlap with `inflight-groups.json`.
- Beyond that, `plan_wave.py` packs groups by cost, not by file. It may merge several file-unions into one group when
  they are related (same subsystem or area) and the group stays under a size cap (notes, files and estimated diff). It
  splits an oversize union by member. Fewer, larger groups are preferred while they stay reviewable, because the fixed
  cost per group (orientation, spec, build, report) dominates.
- The cap is a measured parameter, like train N, recorded by `landing_measure.py` (tokens per fix by group size).

Item 2's drift test checks these invariants (a shared site file is one group; an in-flight overlap is refused; a merge
stays inside the cap; an oversize union splits by member), not "one group per file".
