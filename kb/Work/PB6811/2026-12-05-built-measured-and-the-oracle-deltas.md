# Built: cobolWord carries no predicate; cold parse CPU -43% / -44%; the oracle's expected deltas

Cold `FrontendDriver.Parse` CPU, one parse per process, 10 runs each, median, `--std 85`: g85_f34_03.cob 1062 ms to 602 ms; NC101A.cob 1196 ms to 672 ms (scratch bench E:\COBOL-coord\scratch\pb6811\bench; base = the c244fa45f2 build). Predicated decisions 895 to 700.

Oracle (`compare_oracle.py --base c244fa45f2`): 6 of 24,279 diagnostics differ and 13 trees, all listed in `DEVLOG/pending-pb6811-cobolword-predicates.md`. One loss is recorded as the owner-visible deviation: with an area-A period missing after an entry that holds a foreign word (`01 W-X PIC X FOO` then `05 W-Y`), COBOL0307 is reported alone at 1985 and the COBOL1941 refusal of FOO appears once the period is written. No traceability row stood against PB6811.
