## PB6302: report groups, sum counters and a SUM clause's data-name-1 are judged by the one SR1 verdict

**The mechanism.** `DataBinder.UniqueOrReportAmbiguous` is the one §2023:8.4.2.2.3 SR1 verdict. It handles data-names,
index-names and record keys. The report-section name classes did not use it. `ReportGroupResolution.Resolve` (COBOL1920),
`CounterResolver.SumCounterFamilyFor` (COBOL2145) and their siblings each counted their own candidates, worded the
ambiguity themselves and refused at every option setting.

**Re-probe (before, `--std 2023`).** Strict mode refused all three cases, which is correct. Under `--permissive`:
- `GENERATE DET` of a group two RDs describe was still a hard COBOL1920 error.
- `DISPLAY TOT` with a WORKING-STORAGE TOT beside a SUM entry TOT drew both a COBOL1639 warning and a COBOL2145 error.
- Two SUM entries named TOT were a hard COBOL2145 error.

Two WORKING-STORAGE TOTs, by contrast, drew a warning and resolved to the first declaration.

**Fix.** The verdict now takes an `AmbiguityWording`: the class's code, noun, homonyms and remedy. The count, the edition's
citation and the disposition stay with the verdict. Four sites now build a `NameCandidates` set and hand it to the verdict:
- `ReportGroupResolution.Resolve` passes the groups, plus a count of the data items that share the name
  (`NameCandidates.WithDataItems`).
- `CounterResolver.SumCounterFamilyFor` passes either the counters alone, or the ordinary items of the tier with the
  counters counted as report entries. Every storage section precedes the report section, so `--permissive` takes the data
  item, and ordinary resolution gives the one warning.
- `ReportSectionBinder.SumCounterOperand85` passes the COBOL-85 data division counters that `ReportNames.SumCounterOperand85`
  answers; the name table itself still reports nothing.
- `ReportSectionBinder.ScreenRolledAddend` (COBOL2730) passes the report entries. The sibling sweep found this site; it
  cited the 2023 clause at every edition.

`NameCandidates.Single` no longer indexes an empty item list when the only survivor is a counted entry.
`QualifiedNameClasses` gains `VerdictSites` on the qualified-data-name row, and the new test
`QualifiedNameClassDriftTests.EveryVerdictSite_CallsTheOneVerdict` holds each site to calling the verdict. Docs updated:
`docs/DESIGN.md` and `docs/REPORT_WRITER_DESIGN.md`.

**Behavior changed (the note's target, taken in the fix lane).**
- Under `--permissive` the four ambiguities warn and resolve.
- Strict refusals keep their codes; only the message text changed.
- The four PB5775 homonym goldens now expect the verdict's citation: §2023:8.4.2.2.3 SR1, and §1985:IV.4.3.8.1 SR3 at 85.

**Oracle.** `compare_oracle.py` reports `DIFFERENT — 32 of 23839 cases differ`. All 32 are DIAGNOSTICS lines of these
refusals, with the same code and position and only the text changed. No emitted C# changed.

**Tests.**
- New: `ReportNameAmbiguityVerdictTests`, 5 tests, all Passed.
- Unit drift: `Passed! - Failed: 0, Passed: 67`.
- Conformance subset: `Passed! - Failed: 0, Passed: 1770`.
- `generate.py --check` GREEN; semgrep verify PASS; `work.py check` well-formed.

**Rows.** `closes_rows: []` with a reason.

**Replay (wave 20262216).** The first branch reddened train 20261129T220229Z on three drift tests. It was replayed onto main
after the SymbolTable decomposition:
- `AmbiguityWording` moved from `Binding.Model` to `Binding`. It is binder wording, not backend input, and it names
  `ReportSumFamily` (`BackendContractDriftTests`, `ArchitectureEdgesDriftTests`).
- The COBOL-85 operand's verdict is asked by `ReportSectionBinder.SumCounterOperand85`. The table answers only the counters,
  and `SumCounter85` is deleted, so the name tables still report nothing.
- `binder-member-readers.json` lists `CounterResolver` and `ReportGroupResolution` as readers of the verdict.
- The two-arm cite ratchet falls from 671 to 669.

A COBOL-85 probe (`OCCURS ... DEPENDING ON TOT`, two SUM entries named TOT) draws one COBOL2145 that cites
§1985:IV.4.3.8.1 SR3. Unit drift: `Passed! - Failed: 0, Passed: 30913`. RepoDrift: `Passed! - Failed: 0, Passed: 270`.
Conformance subset: `Passed! - Failed: 0, Passed: 1627`. `generate.py --check` is GREEN (11346), and semgrep verify PASS.
