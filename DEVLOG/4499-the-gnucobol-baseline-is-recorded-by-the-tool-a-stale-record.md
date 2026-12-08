## Entry 4499 — 2026-12-07 16:42 PST — The GnuCOBOL baseline is recorded by the tool: a stale record no longer stops the generator (PB6900)

PB6897 withdrew a test, `generate.py` then refused the whole tree because `baselines/gnucobol.json` still named it, wrote no
`suites/`, and so neither `run.py --record-baseline` nor `measurements.py record` could run: the baseline was edited by hand.
A record naming a test the tree no longer holds says nothing wrong about the tests, so `config.stale_records` and
`measurements.stale_records` now report it apart from `check_tree`: `generate()` prints it, writes the suites and returns RED
(`generate.py --check` and the gate audit stay RED), and the recorders (and `obligations.facts_of_repository`) refuse only on
`reader.refusals`. Self-tests in `generate.py` and `run.py` cover both. DESIGN-conformance-suite.md section 5 says so.

Re-probe: on this tree `generate.py` refused with `REFUSED baselines/gnucobol.json:1: 85 pb5125_relative_write_key_range_pre2014:
no test of the 85 suite has this id` and wrote nothing; after the fix it writes the suites. The baseline was then recorded with
`run.py --compiler gnucobol --record-baseline` in WSL (cobc 3.2.0): 2002 6 to 269 entries, 2014 6 to 156, 2023 6 to 179, 85 2240
to 2242; the 2002 test `read-previous-after-open-indexed` FAIL to PASS (the improvement PB6897's addendum missed) is recorded; the
tool's output agrees with PB6897's two hand edits and no other hand edit survives. `measurements.py record` ran at 85 and 2002.

`pb5125_relative_write_key_range_pre2014` pins WiseOwl's key boundary, which §1985:VIII.1.3.4 leaves to the implementor;
GnuCOBOL accepts key 2 147 483 648 and writes a 25.8 GB file in 10 min 33 s. It is `portable: unverified` now, no guard tweak.
`pb317_open_no_rewind_85` and `pb235_same_record_area_close` cite §2002:12.3.4.2 SR5 on their 2002 legs. Re-recorded:
`wiseowl/status-reads/85.json`, `2002.json`, `wiseowl/points-inputs.json` (the three headers changed; the intended change).
`suite_status --edition 85` rows 791 before and after.

