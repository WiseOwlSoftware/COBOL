# PB3108: a run.py FAIL on an empty output under host load, in BothRunners partition 7 (wave 20262279a, 2026-12-03)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

A broad filtered Conformance run took 8 m 40 s in BothRunners partition 7 and reported run.py FAIL for `85/1985-GR-XV_3_2_4-9` (USE FOR DEBUGGING): expected 'START', got '' (empty output), while the in-process runner said PASS. Run alone it passes in 45 s. The program's run under host load observed nothing, yet run.py reported FAIL where it should read HARNESS NON-OBSERVATION. This is the PB3108 and PB6076 family, with the empty output read as a verdict.

Repro log: `E:/COBOL-coord/scratch/w20262279a/conf1.log`. Source: `E:/COBOL-coord/scratch/reports/w20262279a-PB5580-report.md`, New defects item 1.

Sites: `tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteRunnerDriftTests.cs:195`, `conformance-suite/harness/run.py`. The fix makes an empty program output with no observation a non-observation in run.py, never a FAIL.

PB3108 is landed, so this is an open lead for whoever reopens it; it is an addendum because the mechanism is PB3108's.
