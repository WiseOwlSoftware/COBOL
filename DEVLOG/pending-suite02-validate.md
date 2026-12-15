## The 2002 suite made correct: causes, corrected expectations, the report-file read-back decision

PB7220 (PB7194 phase 2 at 2002). The 1,325 tests GnuCOBOL 2002 failed with no cause each have one: six adjudicators ruled by shard, one refuter read every ruling and overturned 288 and amended 88 (237 of the overturned were non-portable rulings). The convention is that a cause records why cobc failed: a mixed test whose cobc failure is on a mandatory rule is `gnucobol-nonconformance`, and portability is a separate fact. Final counts: gnucobol-nonconformance 955, non-portable-test 263, wiseowl-expectation-defect 107.

Each defect test is corrected from the 2002 text (COMP-1/2/3/5 become FLOAT-SHORT/FLOAT-LONG/PACKED-DECIMAL/BINARY, `SET ... TO ENTRY` becomes `SET ... TO ADDRESS OF PROGRAM`, scaled and floating items are shown through edited items, LINAGE-COUNTER is moved to a PIC 99 item) or withdrawn: `portable: unverified` plus a `NOT PORTABLE:` line when only 2002 accepts it, 2002 removed from `accept` when another edition keeps it. Three tests with a 85 form (`float_intrinsic`, `pb190_reverse_argument_shapes`, `pb420_initialize_float_receiver_85`) keep the 85 source and gain a `_2002` twin, so the 85 line is unchanged.

Decision `kb/Work/PB7220/2026-12-15-report-file-readback.md`: §2002:13.3.4.3 GR4 leaves the report writer logical record structure to the implementor, so a test whose expected output reads a report file back through another connector is not portable; 118 tests are withdrawn at 2002 (three whose point is the code itself keep their place).

The adapter's name shortening has no defect: `run.py#stage` truncates only the staged source name, each test has its own directory, and `g2-copy-replacing-text-word-literal` and `g2-inspect-tally-counter-overlap` are real GnuCOBOL failures.

Re-recorded: status reads at 85, 2002, 2014 and 2023, the variant baseline, the GnuCOBOL and WiseOwl 2002 measurements and the 2002 and 85 points, each because the placements and sources above changed. Seven WiseOwl 2002 failures are recorded, not fixed.
