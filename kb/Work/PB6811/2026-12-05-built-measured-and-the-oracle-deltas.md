# Built: cobolWord carries no predicate; cold parse CPU -43% / -44%; the oracle's expected deltas

Cold `FrontendDriver.Parse` CPU, one parse per process, 10 runs each, median, `--std 85`: g85_f34_03.cob 1062 ms to 602 ms; NC101A.cob 1196 ms to 672 ms (scratch bench E:\COBOL-coord\scratch\pb6811\bench; base = the c244fa45f2 build). Predicated decisions 895 to 700.

Oracle (`compare_oracle.py --base c244fa45f2`): 9 of 24,279 diagnostics differ and 13 trees, all listed in `DEVLOG/pending-pb6811-cobolword-predicates.md`. The review's R1-1 (round 1) found one loss, now fixed: with an area-A period missing after an entry that holds a foreign word (`01 W-X PIC X FOO` then `05 W-Y`), COBOL0307 was reported alone at 1985; `MissingPeriodStream.Violations` now refuses the run the virtual period ends by name (COBOL1941), as at 2023. No traceability row stood against PB6811.
