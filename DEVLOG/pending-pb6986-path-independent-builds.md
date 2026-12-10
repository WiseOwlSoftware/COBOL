## PB6986: path-independent builds, so the program differential carries suite programs across worktrees

The owner's priority of 2026-12-09, change 4 of the tooling review: bring the gate back under its own limit
(`gate_growth.py status`: test phase median 1,010 s over 137 gates against 360 s; the differential carried 31 %).

**Measured first.** Over 52 gate verdicts on this host, the test phase is Conformance's wall time (median 1,028 s; Unit 538 s,
RepoDrift 198 s beside it). In an uncarried Conformance run the suite's accept theory holds 64 % of the test-seconds
(6,029 of 9,364 s), NIST 10 %, the refusal theory 2 %. Tabulating every verdict's `differential` record: a gate re-run in the
worktree of the pass it stood on carried all 19,438 carriable cases, even after a compiler change; a gate in another worktree
carried 12,096, the refusals alone. Comparing two such captures' `oracle-digests.tsv`: 7,342 program digests differed where
4 C# digests did.

**The mechanism.** The runtime's DLL held `E:\COBOL\.claude\worktrees\<name>\src\WiseOwl.Cobol.Runtime\obj\...pdb`, so its
deterministic MVID differed per worktree; an emitted program's portable PDB records each reference's MVID and the program's
deterministic MVID folds in the PDB's hash, so one C# text was a different program in every worktree. Section 3.14.13 said the
program bytes carry no path; it had probed the output directory, not the checkout.

**The fix.** `Directory.Build.props` maps the checkout root to `/_/` (`PathMap`) for every build. The runtime built here and at
a copy in a scratch directory is byte-identical, and three suite programs compiled by the two builds are byte-identical. The
guard `CompiledProgramCacheDriftTests.NoBuild_RecordsItsCheckoutPath` reads each built assembly's CodeView path and its PDB's
document names: RED with the map removed, GREEN with it. DESIGN-test-build-ci.md section 3.14.13 corrected, with the reading.

**What remains** of change 4, filed with its measured loss: PB6988 (47 of 77 gates found no pass at their harness key;
a Conformance test source or a runtime change gives a branch a key of its own) and PB6989 (the capture recompiles about
19,750 programs on every gate, 312 s serial ahead of Conformance when a pass stands).
