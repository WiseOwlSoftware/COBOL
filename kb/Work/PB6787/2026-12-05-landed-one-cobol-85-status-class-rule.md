# PB6787: landed, one COBOL-85 status-class rule read by both checks (2026-12-05, account 2)

This file stands beside the note (CLAUDE.md rule 8). It records the fix of the note and of its Linux-guard addendum.

**The rule.** At COBOL-85 a TERMINATES row's declared condition is pinned by its I-O status class. The class is the first
status digit §2023:9.1.13.1 corresponds to the condition ("The exception condition depends on the first character of the
I-O status value"; `ExceptionCatalog.IoEcOfStatus`, the runtime's one copy of that table), taken among the classes COBOL-85
calls critical: "any that begin with the digit 3 or 4, and any that begin with the digit 9 that the implementor defines as
critical" (§1985:VII.1.3.5 p3, §1985:VIII.1.3.4 p3, §1985:IX.1.3.4 p3). The 1985 meanings are the same conditions: 3 is
"Permanent Error Condition With Unsuccessful Completion" (§1985:VII.1.3.5 GRL2.3), 4 is "Logic Error Condition With
Unsuccessful Completion" (GRL2.4). So EC-I-O-PERMANENT-ERROR (NC401M, status 35) is the 3x class and EC-I-O-LOGIC-ERROR
(ST146A, status 47) the 4x class. All citations checked with `python scripts/spec/cite.py --check`.

**Where it lives.** `CorpusManifest.Cobol85StatusClass` (tests/WiseOwl.Cobol.Tests.Conformance/CorpusManifest.cs) is the
rule. The shell cannot call it, so `scripts/guard-population.sh` carries its tabulation `GUARD_TERMINATES_CLASS_85`
(`EC-I-O-PERMANENT-ERROR=3 EC-I-O-LOGIC-ERROR=4 EC-I-O-IMP=9`), and
`CorpusManifestTests.Cobol85StatusClassTable_IsTheCSharpRule` holds it equal to `CorpusManifest.Cobol85StatusClassTable()`.
The same test holds `scripts/guard-compile.sh` free of `--std`, since the guard reads the 85 report because it compiles at
the NIST edition.

**Both checks.**
- `CorpusManifest.AssertAbnormalEndNames`, 85 arm: the report must match `I-O status <class>[0-9]` (two characters) and
  name no `EC-`. Before this it accepted any `I-O status `. The 2002-and-later arm (the whole EC- name) is unchanged.
- `scripts/guard-verdict.sh#guard_termination_verdict`: it matches the same phrase and refuses a report naming an `EC-`
  name, instead of demanding the EC- name an 85 report no longer prints. A declared condition with no 1985 class is a
  loud REGRESSION. Its verdict line still begins `TERMINATES <EC>`, which `guard-nist-audit.sh` classifies.

**Siblings swept.** The other readers of a TERMINATES row's report are `NistDifferentialTests.NistProgram_MatchesGolden`
and `NistWrittenFilesTests.St146a_FilesLeftAtTheAbnormalEnd_…`. Both call `AssertAbnormalEndNames`, so they are fixed by it.
`guard-nist-audit.sh` reads only the verdict's first two words. `linux-gate.sh:679` filters `TERMINATES EC-` verdict
lines. Neither changes. `CorpusManifestTests.EveryTerminatesNote_IsAWellFormedMarkerOnADivergentRow` now also refuses a
declared condition with no COBOL-85 class. `DocA1Item103WitnessTests` and the other abnormal-end tests compile at the
default edition (2023) and assert EC- names, which this leaves alone.

**Proofs** (this session, on the branch):
- `dotnet test … --filter "DisplayName~NC401M|DisplayName~ST146A|…"`: 12 passed, including
  `NistProgram_MatchesGolden(NC401M)` and `(ST146A)` at the default 85 run.
- Mutation: with NC401M's row declaring EC-I-O-LOGIC-ERROR, `NistProgram_MatchesGolden(NC401M)` failed with
  `Assert.Matches() Failure … Regex: "I-O status 4[0-9](?![0-9])"`. The row was then restored.
- Account 1's real Linux reports through the new guard arm: NC401M (`I-O status 35`) scored `[match] TERMINATES
  EC-I-O-PERMANENT-ERROR (run exited 1 on a 3x I-O status …)`, and ST146A (`I-O status 47`) `[match] … on a 4x …`. With
  the two conditions swapped, both scored `[regression]`.
- `bash scripts/guard-verify.sh --self-test`: `WITNESSES: ALL GREEN`, with new witnesses for the 3x match, each wrong
  class, a three-character status, an 85 report naming an EC-, and a condition with no class.
- `bash scripts/guard-population.sh --self-test`: `PASS (26 checks)`.

**Not done.** The Linux `--legs guard` leg itself was not run from this Windows host. The arm was proved on account 1's
captured Linux stderr files and by the self-test, which drives the real group runner.
