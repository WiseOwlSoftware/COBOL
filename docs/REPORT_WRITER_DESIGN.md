# WiseOwl COBOL — Report Writer (deep-dive design)

> **Status: LIVE / authoritative subsystem design** for the WiseOwl COBOL rewrite (COBOL → idiomatic
> typed-native C# via Roslyn; no byte substrate). This doc CLOSES the SSOT's "designed only to the seam"
> scope flag for Report Writer (`docs/DESIGN.md` §15.5 and its §14 verb table): the subsystem is now
> implemented. The locked invariants and cross-cutting consistency live in the SSOT; spec authority is
> `specs/ISO_COBOL_2023.md` (ISO/IEC 1989:2023) — every behavior below carries its § citation.

## Summary

The Report Writer Control System (RWCS): the REPORT SECTION (ISO §2023:13.8/§2023:13.14/§2023:13.15 + the §2023:13.18 report
clauses) and the INITIATE / GENERATE / TERMINATE / SUPPRESS verbs (§2023:14.9.21/§2023:14.9.16/§2023:14.9.46/§2023:14.9.45), with
the per-report LINE-COUNTER / PAGE-COUNTER registers (§2023:8.4.3.15) and USE BEFORE REPORTING declaratives
(§2023:14.9.49 Format 2).
Validated by NIST RW101A–RW104A (byte-match) **plus a spec-derived conformance net for the report-file CONTENT
the NIST goldens never compare** (`ReportWriterConformanceTests`) — load-bearing because the legacy engine's
report-file content is demonstrably WRONG in two places (see §7); the spec, not the oracle, governs.

**Edition status:** RW is an optional module in COBOL-85 (the NIST RW suite runs `--std 85`) and an optional
language element in 2023 (A.4.11). Its module-level 2002 status is NOT derivable from the 2023 spec text —
flagged as a `VERSION_CHANGE_REFERENCE.md` follow-up row. The '85 clause surface is not edition-gated; the
2002 RW additions ARE (the VersionConformancePass parse arm, 0900 below 2002): PRESENT WHEN (§2023:13.18.41 F1),
VARYING (§2023:13.18.64), the multiple/relative COLUMN forms + COL/COLS/COLUMNS/NUMBERS/ARE spellings (§2023:13.18.14 F1
— the '85 form was exactly `COLUMN NUMBER IS integer-1`), and the multiple-LINE form + LINES/NUMBERS/ARE
spellings (§2023:13.18.35 F1), and (VCR row 7.45, quoted from ISO/IEC 1989:2002 Annex F.2 items 53 and 115)
the word FILLER as a report group entry's name (`VisitReportGroupEntry`), the `+` symbol for PLUS in a relative LINE or
NEXT GROUP operand (`VisitReportRelativeSign`; COLUMN's relative form is gated whole by the COLUMN row) and a SOURCE
operand that is not a bare identifier, or its ROUNDED phrase (`VisitReportSourceClause`). Matrix rows
`report-present-when-2002` / `report-varying-2002` / `report-multi-column-2002` / `report-multi-source-2002` /
`report-multi-line-2002` / `report-filler-2002` / `report-plus-symbol-2002` / `report-source-expression-2002` /
`report-source-rounded-2002`; and (VCR row 7.45 (f)) the word IS of the CODE clause
(`VisitReportCodeClause`), the PAGE clause's width, omitted limit, LAST CONTROL HEADING, DE/CH abbreviations and IS before
a phrase's integer (`VisitReportPageClause`, `VisitReportPageSubclause`), NEXT GROUP NEXT PAGE WITH RESET
(`VisitReportNextGroupClause`), a LINE operand of NEXT PAGE with no integer (`VisitReportLineOperand`), SUM OF, the SUM
clause's ROUNDED and a non-identifier addend (`VisitReportSumClause`, `VisitReportSumGroup`) and a report entry's VALUES
spelling (`VisitValueClause`): rows `report-code-is-2002` / `report-page-forms-2002` / `report-next-page-reset-2002` /
`report-line-next-page-2002` / `report-sum-forms-2002` / `report-value-forms-2002`. Because each is refused at COBOL-85,
the 1985 page regions (`GroupLimits`) never meet OR PAGE or LAST CONTROL HEADING there and need no 1985 arm of their own.

## 1. Architecture (ONE mechanism — compose-at-presentation)

```
ReportSectionBinder.cs            ReportWriterBinder.cs                ReportSectionEmitter.cs
RD → ReportModel                 INITIATE/GENERATE/TERMINATE →        engine field __RPT_n + per-line
  geometry (§2023:13.18.39.4 GR3        BoundInitiate/Generate/Terminate;    compose methods; construction in
  defaults), CONTROL list,       LINE-/PAGE-COUNTER →                 __Activate beside the file
  groups → lines → fields        BoundReportCounterRef                registration; verbs → engine calls
                ↘                                ↘                                  ↘
                         WiseOwl.Cobol.Runtime/IO/ReportWriter.cs — CobolReport
                         (the per-report RWCS engine: the entries the emitted code
                          calls and the statements' order of events), over four
                          owned collaborators in IO/:
                            ReportControlBreaks — CONTROL items, priors, break test
                            PageAdvance         — LINE-/PAGE-COUNTER, page model,
                                                  page feed, the print device
                            ReportGroupPresentation — group prologue and hooks,
                                                  page fit/advance, line numbers,
                                                  NEXT GROUP, GROUP INDICATE, CODE
                            SumCounters         — SUM counters and every addition
```

- **The engine is one entry type over four collaborators** (DESIGN-architecture-review §8.3). `CobolReport`
  keeps every member the emitted code names (registration, INITIATE / GENERATE / TERMINATE, SUPPRESS, the counters, the
  SUM counter images, `NewLine` / `Place`) and writes each statement's order of events once; each step is a
  collaborator's. Only `PageAdvance` writes the report file (`CobolFile.WriteReportLine`, and
  `CobolFile.WriteAdvancing` for the form feed), and only `SumCounters` holds a counter. The behavior table below names each
  rule's method; the type is the collaborator the row's subject belongs to.
- **The engine is a description over one activation's data; what the report keeps between statements is a
  `ReportState`** (`IO/ReportState.cs`): active or not, the page model and the lines not yet written, the sum counters, the
  prior controls, the GROUP INDICATE conditions and the CODE in force. The engine's delegates read the instance's data
  (a SOURCE, SUM or CONTROL operand may be a local-storage or linkage item), so there is an engine for each instance. The
  report belongs to its report file, and a file connector is a static item with one copy in the run unit (§2023:8.6.4), so a
  recursive program or a function keeps the state in its static storage (`__Statics.__RPT_n_State`, INTERPROGRAM_DESIGN
  "The static storage object"): a report initiated in one activation is active in the next, and in an inner one. A CANCEL gives the
  field a new state. Every other unit makes the state with the engine.

- **Every report line is ONE generated compose method** (`Func<string>` over the program instance's typed
  fields), invoked by the engine **at presentation time, after LINE-COUNTER is set to the line's number**.
  This realizes §2023:13.18.53.4 GR1/GR3 (SOURCE is an implicit MOVE "executed before the associated report line
  is printed") and §2023:13.18.35.4 GR6 (LINE-COUNTER set FIRST, then the line printed) **by construction** — a
  `SOURCE IS LINE-COUNTER` item on any group prints that line's own number (the RW103A page-heading check).
- The legacy split composition into TWO mechanisms (runtime-registered byte FieldPlans for auto groups vs
  code-composed byte buffers for details) — a singular-pattern violation and the proven source of its two
  §2023:13.18.53 content bugs. The greenfield has no registration kinds, no byte buffers, no storage offsets.
- **Printable items are SYNTHETIC `DataItem`s** (PicInfo + JUSTIFIED/BLANK WHEN ZERO flags, never added to
  the storage forest — report items are not accessed as ordinary storage, §2023:13.8.6.2.3). Numeric printable items
  are `StoreAsImage`, so every rendering path below yields the printable CHARACTER image directly; their
  `NumProfile` statics are emitted by the RW emitter (`ReportWriterEmitter`) — the field emitter only walks the
  storage forest.
- ⛔ **TWO CLAUSES FILL A PRINTABLE ITEM AND THEY ARE NOT THE SAME RULE**. A **SOURCE** operand
  renders through the orchestrator's ONE MOVE conversion (`ElementaryMoveConverter.Convert`), so a numeric SOURCE
  edits through the printable PICTURE exactly like `MOVE src TO item` (alignment, truncation, editing,
  JUSTIFIED, BLANK WHEN ZERO) — §2023:13.18.53.4 GR1 verbatim. A SOURCE operand that is a GROUP item is a group
  sender, which converts nothing (§2023:14.9.25.4 GR4; §1985:VI.6.19.4 GR5): `TransferImage` asks
  `MoveClassifier.IsGroupSender` and takes `ElementaryMoveConverter.GroupSenderImage`, the sending image fitted to the printable
  item's area, so group `4X7` over `PIC 999` prints `4X7`, not `047`. A **VALUE** operand is an INITIALIZATION and renders
  through the ONE §2023:13.18.63 VALUE recipe the working-storage lane uses
  (`ValueInitializer.InitializerFrom`, reached via `DataEmitter.ValueOf`), because §2023:13.18.63.4 GR21
  imports GR7 — "aligned … except that initialization is not affected by a JUSTIFIED clause and no editing
  takes place" — and GR8 (BLANK WHEN ZERO has no effect for an alphanumeric or national literal), and
  §2023:13.18.63.3 SR34 imports SR11 ("Editing characters in a picture character-string for an alphanumeric-edited
  or national-edited data item do not cause editing of the initial value"). Routing a VALUE through the MOVE
  applied exactly those three excluded transforms: `PIC XXBXX VALUE "AB CD"` printed `AB  C`,
  `PIC X(5) JUSTIFIED VALUE "AB"` printed `   AB`, `PIC ZZZ9 BLANK WHEN ZERO VALUE "0000"` printed spaces —
  each while the IDENTICAL working-storage entry was right. The VALUE lane takes no MOVE.
- ⛔ **BUT THE FORMAT-4 LITERAL IS STILL GOVERNED BY §2023:13.18.63.3, AND ITS EDITION SCREEN IS THE DATA
  DIVISION'S**. SR6 — "literals in formats 1, 2, and **4** of the VALUE clause may be numeric" —
  NAMES this format, and Annex E.3.3 item 43 dates that permission as a COBOL-2023 addition, so a numeric
  literal on a numeric-edited printable item is refused below 2023 exactly as its working-storage twin is. It
  was not: a report entry's VALUE operands are collected by `ExtractValueOperandList` and stored as
  `FieldValueSource`, passing through neither `ScreenValueLiteral` nor `ValidateValueCategory`, so
  `03 COLUMN 1 PIC ZZ9.99 VALUE 10.` compiled clean at `--std 85` and PRINTED ` 10.00` while
  `01 X PIC ZZ9.99 VALUE 10.` was refused there. The bind now asks the ONE screen,
  `ValueLiteralScreen.ScreenNumericEditedNumericLiteral`, once per operand and once the printable item's picture is
  settled (a multi-operand format-4 clause — SR35 — gates each of its literals).
- **Physical output** goes through the report file's ordinary connector (`CobolFile.WriteReportLine`: the line
  and the blank lines above it, released together). The engine tracks `PageAdvance._physLine`, the page line of the report's own last
  record, separately from LINE-COUNTER,
  because a NEXT GROUP clause moves LINE-COUNTER without printing (§2023:8.4.3.15.4 GR4, §2023:13.18.37.4).
  ⛔ **A LINE NUMBER IS A PAGE LINE NUMBER, AND LINE 1 IS WHERE THE STREAM ALREADY RESTS**:
  §2023:13.18.35.4 GR6 prints the line "on the page at that vertical location" and GR7 makes every unoccupied
  line above it blank, and each blank line is a record of its own (`PageAdvance.Write`, docs/conformance/7/DOC-A.1-159.md):
  `target − 1` of them while the page is still empty
  (`_physLine` null, at INITIATE and after the §2023:14.9.16.4 GR6b form feed) and `target − _physLine − 1` once a
  line has been printed on it. Reading the empty page as a line to advance OFF put every line of every
  report one line too low.
  ⛔ **LINE 0 IS A LINE, SO THE EMPTY PAGE IS NOT 0**: in a report not divided into pages a first
  LINE PLUS 0 computes line 0 (LINE-COUNTER 0 after INITIATE, §1985:XIII.3.10.8 GR4d, §2023:13.18.35.4 GR5c),
  and LINE-COUNTER takes that 0. The engine does not clamp it to 1. The empty page is `_physLine == null`. Line 0
  and line 1 both rest on the page's first physical line, and every later line travels by its difference from
  the line before it, so only LINE-COUNTER changed and the file did not. (In a paged report a computed line 0 is
  above HEADING and the binder refuses it, COBOL2199.)

## 2. The engine (`CobolReport`) — spec-keyed behavior table

| Operation | Rules encoded (all cited in code) |
|---|---|
| `Initiate` | §2023:14.9.21.4 GR1a–c (sums←0, LC←0, PC←1), GR2 (active re-INITIATE **raises EC-REPORT-ACTIVE**, no other effect), GR3 (the file is NOT opened here — it shall ALREADY be open OUTPUT/EXTEND, else **EC-REPORT-FILE-MODE** and no action is taken on the report; the detection half of §2023:14.9.27.4 GR7), GR4 (→active). §2023:14.9.49.4 GR10 outranks all three — see the RANGE row |
| `Generate(detail?)` | GR4 first-GENERATE sequence (RH once → PH → CHs major→minor → detail); GR5 subsequent (break: CFs minor→break with PRIOR control values per §2023:13.18.16.4 GR4a — a page advance a footing causes shows its page footing, page heading and OR PAGE headings the prior values from 2002 and the CURRENT ones at `--std 85`, §1985:XIII.3.20.4 GR13, `WithPageGroupControlValues`, VCR row 7.54 — then CHs break→minor); GR2 summary (`GenerateSummary`: no detail printed, but a report with exactly one named detail subtotals for it, `SUM ... UPON`, §1985:XIII.3.20.4 GR11, and then PROCESSES it without printing it: `BeginGroup(detail, print: false)` runs its sum additions, its USE BEFORE REPORTING procedure and its end-of-group reset, §1985:XIII.3.20.4 GR11 b)/d), §2023:14.9.49.4 GR9); GR7 inactive **raises EC-REPORT-INACTIVE** and does nothing; SUM accumulation per §2023:13.18.54.4 GR7c (after break processing) |
| page fit | §2023:13.18.35.4 GR4b absolute (integer-1 > LC) / GR4c relative (trial = LC + Σ relative values ≤ the §2023:13.18.57.4 GR8 lower limit: DE→LAST DETAIL, CH→LAST CH, CF→FOOTING); the chronologically FIRST body group since INITIATE is exempt (GR4); only body groups test (§2023:13.18.57.3 SR15); a first PRESENT line carrying the NEXT PAGE phrase takes no test and the fit is unsuccessful (GR4a — see the LINE NEXT PAGE row) |
| page advance | §2023:14.9.16.4 GR6 in order: PF → physical advance (form feed) → CODE evaluation (`EvaluateCode`) → PC+1, or PC←1 after a NEXT GROUP NEXT PAGE WITH RESET (GR6d / §2023:13.18.37.4 GR6) → LC←0 → PH. The feed itself (b–e) is `PageFeed`, shared with the report heading that stands on a page by itself |
| NEXT GROUP | §2023:13.18.37 — the bound clause is the runtime's own `ReportNextGroup` record on `ReportGroup.NextGroup`, applied by the ONE method `ApplyNextGroup` after a group's last line (GR2). RH (GR3): absolute LC←integer-1, relative LC+=integer-2, NEXT PAGE → the RH is alone on page 1 and `PageFeed` runs with no PF (§2023:13.18.57.4 GR6f 1) and PC←1 when WITH RESET (§2023:14.9.16.4 GR4a). Body (GR4): absolute LC←integer-1 when LC is below it, else integer-1 goes to the SAVE LOCATION with LC←FOOTING, and the next non-dummy body group takes the forced advance then GR4a 1 (absolute first line: LC←saved, fit re-applied) or GR4a 3 (relative: first line at saved+1 unless the group would pass its lower limit — then a second advance and FIRST DETAIL); a TERMINATE next discards the save and restores LC ("no effect at all" — from 2002; at `--std 85` the save stays for the first control footing TERMINATE produces, §1985:XIII.3.10.8 GR3, VCR row 7.58); relative adds integer-2 below FOOTING else LC←FOOTING (an unpaged report has no FOOTING — the distance is added); NEXT PAGE LC←FOOTING and arms the GR6 reset. CF (GR1): only the footing AT the break level applies its clause — at TERMINATE the most major one (§2023:14.9.46.4 GR3b). PF (GR5): absolute/relative move LC, which places a relative RF (§2023:13.18.35.4 GR5b.5). A dummy or SUPPRESSed group never reaches it (§2023:8.4.3.15.4 GR5, §2023:14.9.45.4 GR3). GR4a 2 (a next group opening with an absolute LINE … NEXT PAGE) IS GR4a 1: the advance it names is the one the save location already forces, never a second (docs/CONFORMANCE.md, the LINE NEXT PAGE block). The forced advance is the 2002 and later rule (`SavedNextGroupForcesPageAdvance`, VCR row 7.82): at `--std 85` `PresentBody` runs the ordinary fit test first (§1985:XIII.3.10.8 GR3b — a body group is already on the page) and only a group that fails it advances the page and meets the saved integer in `PlaceAfterSavedNextGroup`, so a LINE PLUS 0 control footing at LINE-COUNTER = FOOTING stays on the page; its presentation empties the save location, because GR3 reads only an integer that "was set when the final body group was presented on the preceding page", so the group that opens the next page starts at FIRST DETAIL. A group of relative lines finds the saved integer moved into LINE-COUNTER at `--std 85` only (§1985:XIII.3.10.8 GR3b, `RelativeGroupLeavesSavedNextGroupInPlace`, VCR row 7.160): the page footing of a second advance reads it. On an OR PAGE heading a page advance prints again the clause applies too, but does not fill the save location (docs/conformance/3/D-RW-OR-PAGE-REPEATED-HEADING.md) |
| LINE NEXT PAGE | §2023:13.18.35.2 Format 1 — `integer-1 ON NEXT PAGE` and the bare `ON NEXT PAGE` operand. ⛔ **A FLAG, NOT A KIND**: `ReportLineModel.NextPage` / `ReportGroupLine.NextPage`, set by `ReportEntryBinder.RepeatedLine` on the group's FIRST report line only (SR7), on an Absolute line (integer-1) or a Relative one (the bare operand), so every phrase-less placement rule stays the one rule. The engine reads it on the group's first PRESENT line (GR4/GR5 — PRESENT WHEN decides which line is first): a body group declares the fit unsuccessful without a test (GR4a) — the chronologically first body group since INITIATE takes no fit test at all, so the phrase does not advance it — and then places by GR5a (integer-1) or GR5b3 (the bare form, the first body group on its page → FIRST DETAIL); a report footing is on a page by itself (GR5a) — `PresentHeadingFooting` takes the bare `PageFeed` (no PH before it, §2023:13.18.57.4 GR6b; no PF after it, GR6f 2) whatever the current page holds from 2002, and at `--std 85` only when some report group is already on the current page, since §1985:XIII.3.10.10 GR3c presents the footing "on a page on which no other report group has been presented" and an empty page is one (`DialectBehavior.ReportFootingNextPageAlwaysAdvances`, VCR row 7.140; the question is asked of `PageAdvance.AnyGroupOnThisPage`, the page's ONE record of the kinds of group presented on it, which `PresentLines` writes and which also answers `FirstBodyOnPage`, `ReportHeadingOnThisPage` and `PageFootingOnThisPage`) — and places at integer-1, or at the HEADING integer for the bare form (§2023:13.18.57.4 GR7f — a DETERMINATION). Syntax rules on COBOL2199, screened once per WRITTEN clause over the flat entry array by `ScreenReportLineClauses` (with SR3/SR5): SR3 (integer ≤ the page limit, or 9999 unpaged), SR5 (unpaged → relative only; the bare operand is not the relative form, as §2023:13.18.37.3 SR3 reads NEXT GROUP NEXT PAGE), SR7 (only the first LINE clause), SR8 (body group or report footing only). SR10a keeps the phrase to a multiple LINE clause's first operand. Pinned by `conformance:cases/8.4.3.15-Report-counters/pb1001_line_next_page` and four negatives |
| line placement | §2023:13.18.35.4 GR5a (absolute → integer-1), GR5b1 RH (HEADING+n−1), GR5b2 PH (RH-on-page aware), **GR5b3 body (FIRST body group on page → FIRST DETAIL, relative value IGNORED; else LC+n)**, GR5b4 PF (FOOTING+n), GR5b5 RF (PF-on-page aware), **GR5c (a report NOT divided into pages: every relative first line, RH and RF included, → LC+n)** — the whole GR5 rule is ONE method, `FirstLineTarget`, asked by all four presentation paths, GR7 subsequent lines (with the GR12 STEP anchor) and the LINE-COUNTER a report heading's or page footing's NEXT GROUP leaves (§2023:13.18.37.4 GR3/GR5). ⛔ **The arithmetic itself is ONE pure helper, `WiseOwl.Cobol.Runtime.IO.ReportLinePlacement`** (`FirstLine`, `SubsequentLine`, `AnchorSeed`, `AfterHeadingOrFootingNextGroup`): the engine asks it with its live LINE-COUNTER and page state (`FirstLineTarget` passes the final LINE-COUNTER of the group GR5 places this one after — the report heading for a page heading, the page footing for a report footing, an earlier body group, any earlier group of an unpaged report), and the binder's compile-time walk `ReportPageGeometry.MinimumLastLine` asks the same functions with the LINE-COUNTER the description fixes, so the screens cannot drift from the run time (`ReportLinePlacementTests` pins both). Then GR6 LC-before-compose, GR8 final LC = last line printed. **GR3 overlap / GR7 a) order**: two lines overlap when they have ONE line number. A line above the line before it does not overlap it: §2023:13.18.35.3 SR6 states the order (a) and the overlap (b) as two rules, and GR3 names the overlap alone; it is printed at its own place, above, and LC names it. So `PageAdvance` keeps the page's lines by number and HOLDS a composed line back while a later line can still be printed on or above it: after each group it writes the lines above LINE-COUNTER and above the lowest line number any group of the report can return to (`ReportLinePlacement.LowestReturn`: an absolute line described after a greater absolute line or after a relative one), which in most reports leaves the last line alone. A relative line with integer-2 zero on the line printed last MERGES its non-space characters into it (one physical line, LC still names it — GR1, §2023:8.4.3.15.4 GR4); any other line on a number the page already holds sets EC-REPORT-LINE-OVERLAP — raised (checking on) it abandons that line and LC is untouched (§2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 resume at the next line), unchecked it is printed over the other. The held lines belong to the FILE CONNECTOR (`FileConnector.HeldLineDrain`, one holder per connector, claimed through `CobolFile.HoldLine` before every write, drained by a page feed, the end of TERMINATE and every CLOSE path); a line whose place the device has passed because another holder drained them goes on the next physical line |
| `Terminate` | §2023:14.9.46.4 GR1 (inactive → **EC-REPORT-INACTIVE**, the statement is unsuccessful), **GR2 (no GENERATE ⇒ NO groups print — only →inactive)**, GR3a–d as ONE bracket: controls→prior (a), CFs minor→major (b), §2023:13.18.57.4 GR6f final-page PF ("immediately followed by" the RF) and the RF (c), and only THEN the restore (d) — so a PF/RF that SOURCEs a control item shows its prior value, GR6 (file NOT closed) |
| controls | §2023:13.18.16.4 GR1 (operand order = hierarchy), GR2 (FINAL highest, never breaks mid-report), GR3 (first GENERATE saves priors; major→minor compare), GR4a (CF composes under restored prior values), GR5 (TERMINATE = most-major break). The SAVED prior = the item's CHARACTER IMAGE via generated get/set delegates (representation-faithful for every category; restore decodes via `ZonedImage.StoreDisplay` for native numeric leaves); the break TEST is the program's own equality comparison (§2023:12.3.6.4 GR11c names the CONTROL clause as an implicit user of the program collating sequence): the emitter passes `AddControl` the collated `CobolString.Compare` a relation condition over the item would render, and none when that IS code-unit equality (no sequence, or a numeric/boolean item). An INDEX data item (admitted at COBOL-85 only, §1985:XIII.3.7.4 GR3b, `EditionInfo.ControlOperandMayBeIndexDataItem`) has no digits, so it is saved and compared as its occurrence number (invariant-culture text), not through the character image. An IMAGE-CARRIED numeric control (zoned, packed, a REDEFINES view) is compared as two numeric operands, `CobolReport.NumericControlEqual` (§1985:XIII.3.7.4 GR3 a, §2023:8.8.4.2.4: zero is one value whatever its sign, so -0 against +0 is no break) |
| SUM | §2023:13.18.54.4 GR1 (ONE counter per ENTRY OCCURRENCE — a repeating entry's counters are a table, `ReportSumFamily` — scale from the entry's PICTURE, and its IDENTITY is that occurrence's id, never GR5's data-name — two entries may legally share one name), GR2 (reset at the end of the group it prints in — EVERY presentation path, the page footing's page total and the report footing included, and also a group with no present line or a SUPPRESSed one (`BeginGroup`) — or, with RESET ON, at the end of its LEVEL's control-footing processing, `ProcessControlFootings`, whether or not a control footing is DECLARED for the level: "If no such control footing is defined, it is assumed to be present and to consist of a 01-level entry alone"; a RESET ON entry's own presence is not asked there — GR10 speaks of "the current instance of the report group" the entry is IN, which SR8 keeps from being that footing), GR10's other half (an occurrence an OCCURS … DEPENDING count excludes is neither printed nor reset — the counter's presence slot ANDs its PRESENT WHEN chain with its occurrence's `ReportSumModel.RepetitionGuards`), GR4 (the counter is the printable entry's source item — `ReportSumCounterPlace`, the ONE place a counter is read and written), GR7c1/c2 (accumulate per GENERATE / per the term's OWN UPON filter — a detail named n times in the phrase adds n times, `SumTerm.Fires` is a COUNT), GR9 (multi-addend). **GR1's SIZE ERROR INDICATOR**: the counter's capacity is the PICTURE's digit count (enforced by the store each addition ends in, through the counter's own `NumProfile`, and by `SumCounter.End` where the results of several addends are added together, for which `AddSum` states it), derived per category by `ReportOperandBinder.SumCounterDigits` — numeric: the 9s; numeric-edited: every DIGIT POSITION (`PicInfo.DigitPositions` — Z, *, floating insertion, not only the 9s: ZZ9 is three digits); alphanumeric / national (edited or not): each character position that is not a B / 0 / / insertion character. **The carrier is `Int128` end to end**: the content and every addition of a `SumTerm`, a `SumAddition` — ONE ADDEND and the sum it goes into, with the `Func<Int128, Int128>` that takes the sum's content and gives its content after the addend's ADD-consistent addition; the procedure division reads and writes the counter as its DISPLAY image (`SumImage` / `SetSumImage`; a store whose characters are not a numeric image keeps them in `SumCounter`'s image, and a reference to them is §2023:14.6.13.2 GR2's EC-DATA-INCOMPATIBLE), and `PicInfo.SumCounterItem` keeps GR1's digit count up to 38 (every numeric PICTURE, ≤ 31 digit positions by §2023:13.18.40.3 SR14; only an alphanumeric/national PICTURE of more than 38 positions is bounded by the carrier). **GR3's "consistent with the general rules of the ADD statement" is literal: each addend's addition is emitted by the ADD statement's own machinery** — GR9 has several addends "summed separately … and the results added together", so from 2002 each addend has a sum of its own (`SumCounter`), tested for size error and stored by itself: a PIC S9V99 counter of 1.000 and -0.005 is 1.00. **The sum of an addend is the counter that a clause of that addend alone would have in the same program**: it starts at the content a reset (GR2) or a store (GR12) set last, so `SUM A B` with B zero is `SUM A` whatever the program does to the counter. The counter holds the results added together after each event's additions (`AdditionPass`). A size error of an addend's sum sets the size error indicator until the reset; results that are past the counter's digits when added together are a size error of whoever uses the counter then — the printable item is spaces (GR4), and a reference raises EC-REPORT-SUM-SIZE from 2014 (`SumCounters.Read`; ambient for the statements of an element that can name a report, `StatementRaiseDeclarations`) — and leave the content as it was, but nothing is lost: `ResultTooLarge` is a state of the results and ends when they fit again (6 and 6, then -5 and -5, in a counter of one digit are 2). At `--std 85` ("adds each individual addend into the sum counter", §1985:XIII.3.19.4 GR9) every addend goes into one sum, which is the counter, as the one addend of a clause does (`DialectBehavior.SumAddendsAreTotalledSeparately`, VCR row 7.164). An addition is: `NumericRenderer.Sum` of the addend (the initial evaluation), `SumInto(counter content, "+", addend)`, or for an arithmetic expression the COMPUTE's operation (`NumericRenderer.Combine`), at the WIDER of the two scales in the unit's lane (the scaled `Int128`, or the SDIDI under a standard mode, §2023:11.9.5.2 GR1/GR3), and `StoreNode(…, raiseOnSizeError: true)` through the counter's profile with the clause's ROUNDED mode, so each sum is stored ONCE at the counter's scale. Aligning the addend to the counter's scale first would cut an addend finer than the counter before it is added: a 9V99 counter fed 1.000 then −0.005 would hold 1.00 where `ADD` gives 0.99. Any `CobolSizeError` / `OverflowException` from that evaluation (a sum past the capacity, an intermediate past the carrier, a PROHIBITED-inexact transfer) is the GR3 size error: the counter keeps its value and the indicator is set. An addition past the counter's capacity is the GR3 size error — the counter keeps its value (ADD ON SIZE ERROR, §2023:14.7.5 1)), the indicator is set, EC-REPORT-SUM-SIZE is raised (fatal, checking-gated); GR4 fills the printable item with SPACES while the indicator is set (unconditionally — the emitted compose asks `SumPresentable`, which also raises); INITIATE (§2023:14.9.21.4 GR1a) and every GR2 reset unset it. The counter carries a LIST of `SumTerm`s — one per `SUM … [UPON …]` group, because §2023:13.18.54.3 SR1 lets the SUM keyword "appear more than once" in one clause and GR7c2 attaches each UPON phrase to ITS group ⛔ The printable item's face of a counter whose size error indicator is set is filled with spaces from 2002 (§2023:13.18.54.4 GR4, `SumPresentable`); at `--std 85` the counter is MOVEd to the item (§1985:XIII.3.19.4 GR4, VCR row 7.57). SOURCE, SUM and VALUE are one brace: an entry writes one. The EC-REPORT-SUM-SIZE of the addition itself (GR3) is raised at the addition from 2014; at `--std 2002` the addition only sets the indicator and the condition is raised when the entry is presented (§2002:13.16.52.3 GR3/GR4, `RaiseSizeError`, `DialectBehavior.SumSizeErrorRaisedAtAddition`, VCR row 7.83). |
| GROUP INDICATE | §2023:13.18.28.4 GR1 — "the same effect as a PRESENT WHEN clause" whose condition is true only on the first GENERATE issued for the current DETAIL group after an INITIATE (a), a page advance (b) or a control break (c). The condition is PER DETAIL GROUP (`ReportGroup.GroupIndicatePending`): `ArmGroupIndicate` sets it on every detail at each of the three events, and `GenerateCore` clears it on the GENERATEd detail AFTER its presentation (so the group's own page-fit advance re-arms what its lines read; a SUPPRESSed or all-absent presentation still consumes it (from 2002; at `--std 85` only a group that presented does, §1985:XIII.3.13.4 GR1, VCR row 7.59) — the GENERATE was issued). The entry the clause is written on (`IReportPresence.IndicatedBy`) has a presence slot like a PRESENT WHEN entry, marked by `ReportGroup.SetGroupIndicated`, and `ReportGroup.IsPresent` adds the condition to a marked slot — so an entry that is not indicated is ABSENT (§2023:13.18.41.4 GR2b): its item places nothing and moves no horizontal counter, and from 2002 its LINE takes no line and counts in no page fit test, and it is no addend (§2023:13.18.54.4 GR11). At `--std 85` the clause ignores "the SOURCE or VALUE clause" and supplies spaces (§1985:XIII.3.13.4 GR1), so only the item's slot is marked and the line stays (VCR row 7.104). A page advance the group itself takes makes the condition true between the page fit test and the lines: `PresentBody` asks for the first present line again after it, and the additions, which come before it, ask `IndicatedWhenPrinted`. GENERATE report-name uses the occasion up from 2002 (docs/conformance/3/D-RW-GROUP-INDICATE.md) |
| USE BEFORE REPORTING | §2023:14.9.49 Format 2 GR8/SR9 — the declarative section binds to the named group (`BoundDeclarative.ReportGroup`). Each statement bound in it is asked two rules in `StatementBinder.BindStatement`: §2023:14.9.49.3 SR11 (it alters no control data item, `ReportWriterBinder.CheckControlDataStores`; the standard does not say whether a performed statement counts, so a store its PERFORMs reach is compiled with the warning COBOL9760 and claimed neither legal nor refused (docs/CONFORMANCE.md D-RW-PERFORMED-CONTROL-STORE), `ReportWriterBinder.WarnOfPerformedControlDataStores` over `ProcedureReach.PerformedBeforeReporting`) and, at COBOL-85, §1985:XIII.3.20.3 SR5's USE half (in a CF, PH, PF or RF procedure it references no control data the SOURCE half also bars, `ReportWriterBinder.CheckControlDataReferences` over `ReportGroupRules.ControlDataReferenceOf`, COBOL6825). The section runs (a `__RunUse` bounded dispatch) just before the group is produced, and AFTER the group's own sum additions — crossfoot and roll-forward (§1985:XIII.3.20.4 GR10 a)–c), §2023:14.9.49.4 GR9b; `BeginGroup`: `ApplyRolled` (with its own pre-hook presence snapshot) → hook → the printing snapshot, which keeps the declarative ahead of the printing presence). ⛔ **Which declarative runs is chosen per STATEMENT, not per group**: §2023:14.9.49.4 GR4 is headed FORMATS 1 AND 2 — a) the qualifying declarative of the source element containing the GENERATE / TERMINATE, else b) a GLOBAL one of the next containing element, repeated outward. So there is NO per-group hook: every unit that can see a report and has a qualifying declarative in its GR4 chain emits `__BeforeReporting_{uid}(int gi, bool globalOnly)` (a non-GLOBAL case runs only when `!globalOnly`; the tail is `__outer.__BeforeReporting_{uid}(gi, true)` while a container up to the declaring program has a GLOBAL one), and GENERATE / TERMINATE hand the engine that selector (`Generate(name, sel)` / `Terminate(sel)`; cached per instance in `__brSel_{uid}`). The engine keys it by `ReportGroup.Index`, assigned by `AddGroup` in report-description order. `ReportWriterEmitter.EmitBeforeReportingSelectors` / `ChainSelects` |
| GLOBAL RD | §2023:13.18.27.3 SR1e / §2023:13.18.27.4 GR1–GR2 — `ReportModel.IsGlobal`; `InheritStep.Seed` offers each container's GLOBAL reports to a contained program (`InheritedGlobals.Reports`), which inherits them at the end of its declaration half (`ReportSectionBinder.InheritContainerReports` → `ReportNames.InheritReport` — nearest container first; a nearer report-name hides only the farther report's NAME, never its groups or sum counters), with its groups and its sum counters (GR1: data-names subordinate to a global name are global). ⛔ Two lists: `ReportSectionBinder` is what a unit DECLARES (constructs, validates, binds the description of); `ReportScope.Visible` is what its procedure division can NAME — every report-name / group / counter / USE resolution reads it, pinned by `GlobalReportScopeTests.ProcedureBinding_ResolvesReportsOnlyThroughVisibleReports`. The report is ONE engine in the declaring program, reached through the `__outer` chain (`ReportScope.Depth` → `PlaceTree.ReportEngine(reportIndex, depth)`; the counter places carry the depth). A contained GENERATE / INITIATE / TERMINATE also requires the report's FD to be GLOBAL (§2023:14.9.16.3 SR3/SR4, §2023:14.9.21.3 SR2, §2023:14.9.46.3 SR2 → COBOL2392). SR4 (no GLOBAL in a class) → COBOL1520 |
| the REPORT-GROUP REFERENCE | ⛔ **ONE funnel, `Binding/ReportGroupResolution.cs`** — THREE sites name a report group by name (`GENERATE data-name-1` §2023:14.9.16.3 SR1, `USE BEFORE REPORTING identifier-1` §2023:14.9.49.3 SR9, and the SUM clause's `UPON data-name-2` §2023:13.18.54.3 SR7 — the DATA-division one, resolved in `ResolveReports`). The two statement sites share the parse rule `reportGroupReference` (`cobolWord ((IN|OF) reportName)?` — §2023:8.4.2.2.2 Format 1's file-report-qualifier, the only qualifier a level-01 group has; §2023:8.4.2.2.3 SR3 makes IN ≡ OF) and the one resolver. It collects EVERY candidate (the groups, and the data items an unqualified name shares its spelling with) and hands the set to the ONE §2023:8.4.2.2.3 SR1 verdict, `ReferenceUniqueness.UniqueOrReportAmbiguous`, which reports **COBOL1920** when more than one survives and owns the `--permissive` disposition (a warning and the first report's group) and the edition's citation, as it does for a sum counter (**COBOL2145**, `CounterResolver.SumCounterFamilyFor`, `ReportItemReferences.SumCounterOperand85`) and a SUM clause's data-name-1 (**COBOL2730**, `ReportSumResolver.ScreenRolledAddend`); each supplies only its words (`AmbiguityWording`), and `QualifiedNameClasses` registers the four as verdict sites; returning on the FIRST match would silently bind the same 01-level name in two RDs to whichever report was written first. |
| the BEFORE REPORTING RANGE | §2023:14.9.49.4 GR10 — a GENERATE, INITIATE or TERMINATE executed **within the range of** a USE BEFORE REPORTING declarative sets EC-FLOW-REPORT, is **unsuccessful**, and leaves **the state of the report unchanged**. `RunBeforeReporting` — the ONE funnel every presentation path uses — brackets the statement's GR4 selector with `RunUnit.ReportFlow.Enter()/Exit()` (a `finally`, so a fatal EC out of the declarative cannot latch the range), and the three verbs consult `InBeforeReporting` first. ⛔ **The range is the RUN UNIT's, not one report's and not one program's**: GR10 attaches no element qualifier where §2023:14.9.18.4 GR6 attaches one explicitly for EC-FLOW-GLOBAL-GOBACK ("… in the same program as the GOBACK statement"), and the standard's other flow rules read the same way (§2023:14.9.32.4 GR1's "within the range of an input procedure"). A per-`CobolReport` flag would pass `conformance:cases/14.9.49-USE/pb326_flow_report_cross_report` while being wrong. A DEPTH, not a bool — two different groups' declaratives nest. ⛔ **At COBOL-85 the same question is asked at COMPILE time** (§1985:XIII.4.9.3 SR3, second sentence: "A PERFORM statement in a USE BEFORE REPORTING procedure must not have GENERATE, INITIATE, or TERMINATE statements in its range."; COBOL7234): `VersionConformancePass.GateBeforeReportingPerformRange` reads the static range of each out-of-line PERFORM written in a USE BEFORE REPORTING section through `ProcedureReach.Closure` (§1985:VI.6.21.4 GR11) and reports a GENERATE, INITIATE or TERMINATE there, at the PERFORM, so the run-time rule above is unreachable at 85 |
| a RESUME in the declarative | §2002:14.8.45.3 GR9 makes the declarative "implicitly performed" by the GENERATE or TERMINATE, so a RESUME it executes ends that statement: AT NEXT STATEMENT continues after it (§2002:14.8.31.3 GR2), AT procedure-name is a GO TO (GR3), and a TERMINATE of several reports goes on with the next implicit TERMINATE (§2002:14.8.42.3 GR4). The selector answers a `DispatchResult` (`Func<int, int>`: `NoHandler` when no declarative qualified, else what `__RunUse` returned; `Normal` in a compilation with no EC model, where no RESUME exists), and `RunBeforeReporting` throws a RESUME action as `RaiseResumeSignal`, the one landing a runtime raise site's RESUME has. The statement's catch is its `BoundActivationSite`, which `ReportWriterBinder.Presenting` gives each presenting statement (each implicit TERMINATE, not the series) whose report has a USE BEFORE REPORTING declarative in the element, and `EcCheckingEmitter.EmitActivationSite` emits when the unit has a RESUME statement (`PresentsResumableDeclarative`). Nothing after the declarative is performed; the control items a break or TERMINATE swapped for their priors are restored in a `finally` (`GenerateCore`, `TerminateCore`), and the priors are not adopted. Determination D-RESUME-BEFORE-REPORTING (one behaviour at 2002, 2014 and 2023; the 2014/2023 reading and the abandonment policy) |
| SUPPRESS | §2023:14.9.45 — `SUPPRESS PRINTING` names its GROUP (`BoundSuppress.Group`, `__RPT_n.SuppressPrinting(groupIndex)`), and the engine honours it only while THAT group's own BEFORE REPORTING hook runs (`RunBeforeReporting` scopes `_hookGroup`/`_hookSuppressed`: cleared on entry, restored on exit) — GR1 "only for the report group named in the USE procedure", GR2 current instance only; reached by a PERFORM from elsewhere (§2023:14.9.49.3 SR4) it has no effect. The target group is the lexically-enclosing USE BEFORE REPORTING group, resolved at bind from `BindCursor` ∈ the declarative's pc range (GR1); a SUPPRESS outside such a procedure is COBOL1581 (SR1). GR3 a–d inhibit printing / page advance / NEXT GROUP / LINE-COUNTER, but NOT sum accumulation (GR7, already done in Generate) nor the end-of-group sum reset (GR2) — so a suppressed control footing's totals stay correct (only PRESENT WHEN / ODO absence skips the reset, GR10). Body groups run `EndOfGroupSumReset` on the suppressed path; heading/footing groups (no reset) return after the hook |
| PRESENT WHEN | §2023:13.18.41 Format 1 — ⛔ **ONE PRESENCE SNAPSHOT PER GROUP PRESENTATION**. The emitter gives each report group with a conditioned entry a generated probe (`__RPT_P_{r}_{g}(bool[])`, `ReportPresenceEmitter.PresencePlan`) holding one slot per conditioned LINE (its chain AND its enclosing OCCURS … DEPENDING counts), per conditioned printable ITEM (its field-local chain AND its repetition guards) and per conditioned SUM entry the group prints (its full chain); the engine runs it ONCE per presentation (`BeginPresentation` → `ReportGroup.SnapshotPresence`), BEFORE any LINE processing (GR2; §2023:13.18.38.4 GR13 for DEPENDING) and AFTER the USE BEFORE REPORTING selection, and the placement, the page-fit trial, the compose (`__RPT_n.IsPresent(g, k)`) and the sum reset all read the same answers. An item's chain evaluated inside its compose would run after the page advance the group's own fit test had caused, where a page heading's declarative could change it, and a SUM entry's chain evaluated again at the end of the group could disagree with it. A GROUP INDICATE entry has a slot too, but its condition is not in the snapshot: it is engine state the group's own page advance re-arms (§2023:13.18.28.4 GR1), which `ReportGroup.IsPresent` adds to the slots `SetGroupIndicated` marked. ⛔ **A chain that names a VARYING counter is evaluated per occurrence** (§2023:13.18.64.3 SR2, §2023:13.18.38.4 GR11): the binder scopes each condition with the counters of the entry it is written on and of the entries enclosing that one (`ReportWriterBinder.BindPresentWhen`), records them on the line, item, SUM counter or unprintable item as `PresentCounters`, and the probe declares them (`EmitVaryingCounters`) in a block around that slot's test at the occurrence the slot stands for — one slot per placement of an item whose own multiple COLUMN entry declares the counter (`PresenceSlotCount`). ⛔ **That order is a DETERMINATION, not a reading**: §2023:14.9.49.4 GR9d performs the declarative "Before the processing of any LINE clauses defined for the report group" and GR2 evaluates condition-1 "before the processing of any LINE clauses for the report group" — the SAME boundary, with no rule ordering them, and both precede the page fit test (GR9 c); §2023:13.18.41.4 GR3d. It is settled this way because the reverse makes a declarative's execution depend on data the declarative exists to set: condition-1 is any condition (§2023:13.18.41.2), typically over the very items §2023:14.9.49.4 GR8 lets the procedure prepare ("just before the named report group is produced"), and a level-01 PRESENT WHEN would otherwise silently suppress the procedure that would have made the group present. Witnessed by `ReportWriterConformanceTests.UseBeforeReporting_PresentWhen_DeclarativeRunsBeforeTheConditionIsEvaluated`; an absent line is SKIPPED so the next relative line re-anchors on LINE-COUNTER (GR2b — the line collapse); the fit-test form, the trial sum, and the GR5 first-line placement key on the first PRESENT line (§2023:13.18.35.4 GR4/GR5; absent relative lines excluded from the trial, §2023:13.18.41.4 GR3d); no PRESENT line ⇒ no fit test, no printing, no counter movement and no NEXT GROUP (a dummy group, §2023:8.4.3.15.4 GR5) — but the group's processing still ENDS, so its end-of-group sum reset runs (`BeginGroup`): GR2b omits the ENTIRE group only for an absent LEVEL-01 entry, whose condition every counter of the group carries in its chain, so those counters are not reset anyway; an absent SUM entry is neither printed (the compose reads its slot) nor reset (`EndOfGroupSumReset` reads the same slot — GR3g/§2023:13.18.54.4 GR10); absent printable items place nothing and never advance the horizontal counter (GR3e/GR3f) |
| VARYING | §2023:13.18.64 — per-repetition counters over the multiple-COLUMN repetition vehicle (SR1): compose-local `Int128`s (GR1 — "an independent temporary integer data item that shall be large enough to contain the maximum expected value"), first occurrence ← FROM (default 1, GR3a — re-evaluated per presentation), += BY per repetition (default 1, GR3b); each value persists through its occurrence (GR4 — `SOURCE IS counter` renders it, GR4 NOTE). FROM/BY land through `CobolReport.VaryingInteger` in their own lane (fixed point unscaled at its scale, binary64, or the standard-decimal intermediate); a noninteger value raises EC-REPORT-VARYING (GR5, fatal, bound to GENERATE/TERMINATE through `EcBinder`'s report-production names) and, with checking off, takes the value's integer part — GR5 leaves the print line undefined (§2023:A.2 item 63) |
| multiple/relative COLUMN | §2023:13.18.14 F1 — a multiple COLUMN clause defines one printable item per operand (GR12); relative (PLUS) operands place at `horizontal counter + integer-2` (GR8) with the counter starting at 0 (GR7) and set to each placed item's rightmost column (GR9) |
| the VALUE / SOURCE OPERAND LIST | ⛔ **ONE list, ONE cycling reader, ONE syntax screen**. ISO writes the same two rules twice, once per clause: §2023:13.18.63.3 SR35 = §2023:13.18.53.3 SR6 (a multi-operand clause requires a repeating entry — §2023:13.15.4 GR3 — and an operand count equal to its repetitions, or that number multiplied by the repetitions of successive higher repeating entries) and §2023:13.18.63.4 GR23 = §2023:13.18.53.4 GR4 ("successive operands are assigned to successive repeating printable items, horizontally and then vertically … If no further operands remain, assignment begins again from the first operand"). So `ReportFieldModel.Sources` is a LIST (a single-operand clause is a one-element list), `ReportFieldModel.SourceAt(rep)` is the only per-repetition reader — indexed by the repetition ORDINAL, which is what makes GR23's last sentence true by construction ("If any of the printable items are suppressed as a result of a PRESENT WHEN clause … operands are nevertheless assigned to them"), and `ReportOperandBinder.ScreenRepeatingOperandCount` is the ONE screen, fed by both clauses with its own diagnostic each (**COBOL2012** VALUE / **COBOL2013** SOURCE) and the repetition chain read off the entry scope stack. GR23's wrap-around sentence is REACHABLE because both repetition axes are — a repeating entry subordinate to another one has more placements than a conforming operand count, `conformance:cases/13.15-Report-group-description/pb565_report_vertical_repetition` lines 30–31 — and `ReportOperandListDriftTests` asserts it on the model |

**The four statement-precondition conditions, and what `>>TURN` does and does not gate.** EC-FLOW-REPORT
(§2023:14.9.49.4 GR10), EC-REPORT-ACTIVE (§2023:14.9.21.4 GR2), EC-REPORT-FILE-MODE (§2023:14.9.21.4 GR3) and
EC-REPORT-INACTIVE (§2023:14.9.16.4 GR7 / §2023:14.9.46.4 GR1) are Table 13 **Fatal**, and each rule states its LENIENT
outcome outright — "no other effect", "no action is taken on the report", "the execution of the statement is
unsuccessful", "the state of the report is unchanged". So the engine's **return is unconditional** and only the
**raise** is gated by checking (§2023:14.6.13.1.1), exactly as for EC-FLOW-SEARCH / EC-BOUND-TABLE-LIMIT. The raise
channel is the ordinary one: `EcBinder` binds a PRECISE `BoundEcChecked` wrapper on `BoundInitiate` /
`BoundGenerate` / `BoundTerminate`, the statement guard (`EcCheckingEmitter.Gates`) sets the condition's
checking around the statement, and `CobolReport` calls `RaiseIfEnabled` with it — which raises a
`CobolFatalException` the statement guard catches for USE-F3 dispatch / RESUME. Each of the four has its raise site in `CobolReport`.

A MULTI-NAME INITIATE or TERMINATE is several statements, not one: §2023:14.9.21.4 GR5 and §2023:14.9.46.4 GR4 make it
"the same as if a separate … statement had been executed for each report-name-1 in the same order", and both
add "processing resumes at the next implicit … statement, if any" for a declarative that ends in RESUME … NEXT
STATEMENT. `BindInitiate` / `BindTerminate` therefore build ONE `BoundInitiate` / `BoundTerminate` per
report-name inside a `BoundImplicitSeries`, and the checked wrapper distributes over its members — so the
statement guard a raise from `__RPT_n.Initiate()` unwinds to is THAT report's, and a resume lands on the next
report rather than past the whole verb (CONDITIONS_EXCEPTIONS_DESIGN D11, "The
MULTI-OPERAND arm").

**The GR4c trial-sum ambiguity (decided):** the 2023 wording "incremented by integer-2 for each *subsequent*
LINE clause" is ambiguous for the FIRST relative line's integer-2. The NIST goldens + the legacy resolve it
as **trial = LINE-COUNTER + Σ integer-2 over ALL relative lines** (RW103A overflows exactly at LC=25 with
LAST DETAIL 25 and one `PLUS 1` line); GR5b3 then ignores the first line's relative value on the new page
anyway. Encoded as Σ over all; the alternative reading prints one detail past LAST DETAIL and cascades
off-by-one through every later counter check.

## 3. Binding (`ReportSectionBinder.cs`, `ReportSection/`)

- **One concern, two phases and the parts they compose** (`Binding/ReportSection/`, DESIGN-architecture-review §8.3 (12)).
  `ReportSectionBinder` (`Binding/ReportSectionBinder.cs`, `DataBinder.ReportSection`) binds the RD entries;
  `ReportResolver` (`DataBinder.ReportResolution`) resolves them once the data division is built; `ReportItemReferences`
  (`DataBinder.ReportReferences`) answers the report-item refusal other sections ask (`ReportEntryReferenceRefused`,
  §2023:13.8.6.2.3). The facts it produces are `ReportScope` (`Binding/Bound/Reports/ReportScope.cs`,
  `DataBindState.Reports`): the reports a unit `Declared`, the `Visible` ones (its own, then its containers' GLOBAL ones),
  each report's `Depth`, the sum counters, the refused PRESENT WHEN conditions, and the name lookups over them
  (`EntriesNamed`, `NearestInScope`; the report entry arm of the one name-set resolver, `NameSet.NearestInNameSet`, reads `EntriesNamed`). The report model types (`ReportModel` and what it holds) are
  `Binding/Bound/Reports/ReportModel.cs`. The two phases are the only writers of the scope; every later phase reads it.
- `BindReportSection` runs in `DataBinder.Bind` right after `BindFileSection`; `ResolveReports` runs
  post-build after `ResolveFiles` (the FILE STATUS capture-then-resolve pattern — ONE resolution point).
- **Geometry defaults** per §2023:13.18.39.4 GR3 (HEADING→1; FIRST DETAIL→HEADING; LAST CH→LD else FOOTING else
  limit; LD→FOOTING else limit; FOOTING→LD else limit). No PAGE clause ⇒ unpaged (GR2a — one page of
  indefinite length; fit/advance machinery inert).
- **Line-building rule** (§2023:13.15): walking a group's entries in declaration order, an entry with a LINE
  clause OPENS a new report line (**LINE is legal at ANY level** — RW101A puts `LINE PLUS 1` on an 03; a
  binder that reads LINE only at the 01 produces a lineless group and a never-moving LINE-COUNTER); an entry
  with a COLUMN clause appends a printable field to the CURRENT line. TYPE abbreviations per §2023:13.18.57.3 SR9.
- **EVERY integer-n OF THE REPORT WRITER IS A LITERAL POSITION, AND ONE RULE SAYS SO**. §2023:5.5 SR1 calls
  an `integer-n` "a fixed-point integer literal" and §2023:13.10.3 SR2 lets a constant-name stand "anywhere that a format
  specifies a literal of the class and category of constant-name-1", so `LINE PLUS KL`, `COLUMN KC`, `COLUMN PLUS KR`,
  `NEXT GROUP PLUS KG`, every integer of the PAGE clause (LIMIT, the COLUMNS width, HEADING, FIRST DETAIL, LAST
  CONTROL HEADING, LAST DETAIL, FOOTING) and `OCCURS … STEP KS` are legal. The grammar spells each of them
  `integerOperand : integerLiteral | cobolWord` (`CobolExpressions.g4`, beside `integerLiteral`) — the rule the OCCURS
  bounds wrote privately as `occursBound` before — and no integer slot of the report-writer grammar (or any other)
  spells a bare `integerLiteral`, so every such clause admits a constant. The binder reads every one through the ONE `IntegerOperandConstants.IntegerOperandValue` (the OCCURS reader,
  generalised): the integer as written, or the integer constant's value, which §2023:13.10.4 GR1 makes "as if the literal
  were written" and therefore meets what the written literal meets — §2023:5.5 SR1's unsigned/nonzero default with each
  clause's own zero permission (`IntegerOperandRules.Slots`, classified by the CLAUSE that owns the operand, not by
  the carrier rule) and the host limit (COBOL2427). A constant that is not an integer is COBOL1547, a zero one
  COBOL2386. The value is memoised per operand node because the report binder replays a repeating entry's
  subtree (§2023:13.18.38.4 GR10) and one bad constant is one diagnostic.
- **PLUS and + are ONE grammar fragment**: `reportRelativeSign : PLUSWORD | PLUS` is the only
  spelling of a relative operand in `CobolReportWriter.g4`, referenced by the LINE, COLUMN and NEXT GROUP
  productions (§2023:13.18.35.3 SR1 / §2023:13.18.14.3 SR2 / §2023:13.18.37.3 SR2 each print "PLUS and + are synonyms"), and
  every binder reader asks `reportRelativeSign()`.
- **NEXT GROUP** (§2023:13.18.37) is captured on its level 1 entry's group during the walk and bound
  by `BindNextGroupClauses` once the RD's groups are complete (the TYPE clause may follow it in the entry, and
  SR6a/SR6c/SR7 read the group's lines). It screens §2023:13.15.3 SR6 over the flat entry array and §2023:13.18.37.3
  SR1/SR3/SR4/SR5/SR6/SR7 per group on **COBOL2284**; "the minimum last line number of the report group" is
  the GR5/GR7 placement walked over the group's UNCONDITIONAL lines (`MinimumLastLine` — a PRESENT WHEN or
  OCCURS DEPENDING line may be absent, and absence can only leave the last line higher up). The binding is the
  runtime's own `ReportNextGroup` record, which the emitter writes verbatim. At `--std 85` SR1's page-limit bound is not
  asked (it is COBOL-2002's): §1985:XIII.3.16.3 SR2 bounds both integers to three significant digits, and each group
  type's presentation rules bound the rest; a relative body-group integer is bounded by nothing, since §1985:XIII.3.10.8
  GR6b stops LINE-COUNTER at the FOOTING integer, and an absolute page footing integer keeps §1985:XIII.3.10.9 GR4a's
  page-limit half.
- **A REPEATING ENTRY IS A SUBTREE REPLAY, AND THAT IS THE ONLY REPETITION MECHANISM** (§2023:13.18.38 format 3 —
  `OCCURS [ integer-1 TO ] integer-2 TIMES [ DEPENDING ON data-name-1 ] [ STEP integer-3 ]`).
  `ReportOccursOf` reads the clause and enforces its syntax rules (one bundled code, `COBOL2021`: SR1a no
  OCCURS on an 01 entry · SR10 nesting only without DEPENDING (asked of the repetitions an OCCURS clause writes, `ReportOccursSpec.FromMultipleLine` false; a multiple LINE clause is no OCCURS clause, §2002:13.16.36.2 SR9), and at most seven
  levels of repetition, a multiple LINE and a multiple COLUMN clause counted (`ReportEntryFamily.LevelsOf`, the count of a sum counter's subscripts; COBOL2646) · SR16 bounds · SR17 integer data-name-1 · SR24
  TO⊥DEPENDING together · SR25 STEP required over an absolute COLUMN · SR26 integer-3 keeps consecutive
  repetitions apart, asked of the placed items by the layout screens · SR27 a DEPENDING entry is followed only by its subordinates · and the DYNAMIC/KEY/INDEXED phrases,
  which belong to formats 1, 2 and 4). `BindReportEntries` then binds the entry AND every entry subordinate
  to it once per repetition. **Replaying the subtree is what makes GR11 free** — "any PICTURE, USAGE, SIGN,
  VALUE, JUSTIFIED, BLANK WHEN ZERO, or GROUP INDICATE clauses have the same effect on each repetition as
  they would on a single data item without the OCCURS clause" is satisfied by running the whole clause binder
  again, not by teaching each clause about repetition; §2023:13.18.63.4 GR21's import of GR9 (a VALUE reaches
  every occurrence, both the *contains* and the *subordinate to* leg) rides it unchanged.
  - **THE AXIS is fixed once** (§2023:13.18.38.4 GR10/GR12), on `ReportOccursSpec.Axis`: GR10a/GR10b and
    GR12a/GR12b are the COLUMN arms, GR10c/GR10d and GR12c/GR12d the LINE arms, so the same integer-3 is a
    horizontal interval on one entry and a vertical one on another. An entry that contains, or has subordinate
    to it, a LINE clause repeats VERTICALLY; every other repeating entry repeats horizontally. Every reader
    asks `ReportGroupBuild.Shift(axis)` / `Undisplaced(axis)`, never `Spec.Step` directly, so integer-3 can
    never displace on the axis it does not belong to.
  - **THE MULTIPLE LINE CLAUSE IS THAT SAME REPLAY**, because §2023:13.18.35.4 GR9 says so: "A multiple LINE clause
    is functionally equivalent to a LINE clause with a single operand, together with a simple OCCURS clause
    whose integer is equal to the number of operands of the LINE clause, except that the multiple LINE clause
    allows the report lines to be defined at unequal vertical intervals." `ReportEntryBinder.ReportRepetitionOf`
    builds exactly that — a simple, STEP-less, vertical `ReportOccursSpec` — and the repetition ORDINAL then
    selects the LINE operand. §2023:13.18.35.3 SR10 a/b/c/d and SR4 are screened on **COBOL2199**; SR10d (no
    OCCURS in the same entry) is what keeps §2023:13.15.4 GR3's repetition count single-valued.
    **At level 01 the clause is legal and the group is still ONE group**. SR10 states no level
    restriction, and GR9's equivalence is of FUNCTION (the report lines the clause defines), not of syntax: the OCCURS
    clause's own syntax rules do not carry over (SR25 would demand a STEP phrase of every absolute multiple LINE
    clause, and none exists), so §2023:13.18.38.3 SR1a's bar on an OCCURS clause at level 01 is not a bar on this
    clause. `BindReportEntry` opens a report group only on a level-01 entry's FIRST repetition (`opensGroup`); the
    replays multiply its lines. A replay that opened one group per operand would make `ReportGroupResolution` find
    the name twice in one RD (a false COBOL1920).
  - **Placement** (§2023:13.18.38.4 GR12) is `ReportColumnKindModel` horizontally and `ReportLineKindModel`
    vertically, built by the twin helpers `RepeatedPlacements` and `RepeatedLine`: the displacement
    Σ ordinal × integer-3 is ADDITIVE over the enclosing repeating entries OF THAT AXIS, so an `Absolute`
    operand simply moves by it. A relative
    operand has no compile-time column, so its first repetition is an `AnchorSeed` — it places as GR8 says
    and remembers the column in a compose-local `__raN` — and the later ones are `AnchorStep`, placing at
    anchor + displacement. The anchor and not the horizontal counter is the datum because GR12 measures from
    the preceding occurrence's LEFTMOST while §2023:13.18.14.4 GR9's counter holds its RIGHTMOST. An occurrence
    that is wholly absent keeps the layout its entry takes when present (D-RW-ABSENT-OCCURRENCE-STEP). With no STEP
    phrase nothing is displaced — GR12's closing sentence gives the interval to the relative COLUMN numbers,
    which the replayed operand reproduces against the counter.
  - **Vertically the same shape, one storage level up**: an absolute LINE clause displaces to
    integer-1 + Σ ordinal × integer-3 and stays a compile-time constant (§2023:13.18.38.3 SR25a/SR25b REQUIRE the
    STEP phrase there, so the constant always exists); a relative LINE clause has no compile-time page line,
    so its first occurrence seeds an engine-held anchor (`ReportGroupLine.Anchor`, cleared per presentation)
    with the line it lands on and later occurrences are `ReportLineKind.Step`, placing at anchor +
    displacement. The anchor and not LINE-COUNTER is the datum because GR12d measures from "the line they
    occupy in the preceding occurrence" while §2023:13.18.35.4 GR1's LINE-COUNTER holds the last line PRINTED, and
    the lines between them belong to the intervening occurrences. The page fit test of §2023:13.18.35.4 GR4c places the
    present lines by the same rule (`ReportGroupPresentation.LowestLine`) and takes the lowest of them, "the expected position
    of the last line of the report group", so there is no second arithmetic to agree with. The engine's four group presentations share ONE subsequent-line rule, `SubsequentTarget`
    (GR7 + GR12c/GR12d); before the vertical axis they were four copies of `LINE-COUNTER + integer-2`.
  - **DEPENDING** (GR13) is a presence test composed into the SAME snapshot slot as the PRESENT WHEN chain —
    per PLACEMENT horizontally (`EmitFieldPlacements`) and per report LINE vertically (`LinePresent`), read
    "just before the processing for the first LINE clause of the report group" (the group's presence probe), because a
    repetition the count excludes does not EXIST and on the vertical axis that is a whole absent line, not a
    blank one — so the two suppressors §2023:13.18.63.4 GR22 names cannot drift: repetition *n* appears iff
    `n < (data-name-1 ∈ [integer-1, integer-2−1] ? data-name-1 : integer-2)`. Every repetition is BOUND
    either way, which is GR23's "VALUE operands are nevertheless assigned to them, even though they are not
    printed".
  - **A VARYING COUNTER IS THE DATA ITEM OF ITS ENTRY** (§2023:13.18.64). GR1 gives "each entry
    containing a VARYING clause" its counter, SR2 scopes it "only within the current entry or a subordinate entry"
    and SR3 lets a subordinate entry's FROM and BY name it. So the counter is a `ReportVaryingModel` made by
    `VaryingCountersOf` ONCE per written entry per enclosing occurrence — in `BindReportEntries`, around the entry's
    replay, so every repetition shares it and a group entry's counter exists though no printable field of its own
    carries one — and `ReportGroupBuild.Varying` is the scope stack of the entries whose subtree is being bound
    (the declaring entry, its counters, and the repetition frame whose ordinal is the occurrence in hand). Each
    printable field snapshots the counters in scope as `ReportVaryingUse`s (counter + the occurrence of its DECLARING
    entry the placement lies in), and so do the occurrences of an entry with no COLUMN clause and each sum counter
    (`ReportSumModel.Varyings`); `ReportWriterBinder.BindCounters` binds a counter's FROM and BY for whichever of them, or
    PRESENT WHEN chain, reads it first. GR3's "first occurrence" restarts with every occurrence of an enclosing
    repeating entry, because the counter is a new instance there. `ScreenReportVaryingClauses` asks SR1/SR2/SR3 once
    per WRITTEN entry over the flat entry array (so a replay cannot multiply them); the arm of SR2 that asks what ELSE
    defines the name runs in `ResolveReports`, over `ReportModel.VaryingNames`, once the whole source element is
    described. A name is read through the scope: `ReportWriterBinder.VaryingExpr` (the operand and expression
    binders, right after the report counters) and the subscript renderer's `ResolveSubscriptName` both ask the symbol
    table (`SymbolTable.Identify`, `NameClass.ReportVarying`) with `ReferenceResolver.ReportSite` as the reference's site: the
    resolver of one entry's clause binding is constructed over the counters in scope there (`BinderContext.InVaryingScope`): a counter is no data item, so it is in
    no data-name table, and the SR2 walk over an RD's entries is the table's too (`ReportNames.VaryingCountersOf`).
    **Emission.** Each placement runs in its own `{ }` block (`EmitVaryingCounters`) that declares every counter in
    scope as the one compose-local `__kv{Uid}` (the counter's `ReportVaryingCounter` `StatementLocal`, spelled by
    `LocalNames.Of`) at its occurrence's value, declaring entries outermost first because
    a FROM or BY may name the counters above it. Occurrence `n` of the declaring entry holds the closed form
    `FROM + n × BY` — never an accumulator spanning replays, since a replayed entry is one field per repetition. The
    forms are equal, not approximate: GR3 adds arithmetic-expression-2 itself and both operands truncate to scale 0
    once. The one exception is a BY that names a counter of its OWN entry (SR3's "same VARYING clause", `Recurrent`):
    its additions differ with every step, so the entry's counters are advanced `n` times in clause order from FROM
    (CONFORMANCE.md §3 "VARYING counters of one clause").
  - **SR25, LEG BY LEG** — "The STEP phrase shall be specified if the entry: a) contains an absolute LINE
    clause, or b) has an entry with an absolute LINE clause subordinate to it, or c) contains an absolute
    COLUMN clause, or d) is subordinate to an entry with a LINE clause and has an entry with an absolute
    COLUMN clause subordinate to it." a) ∪ b) is one subtree scan; c) and d) are NOT — c) asks about the
    entry's own clause and d) adds GR12b's "being itself subordinate to an entry with a LINE clause". Reading
    c/d as a single subtree scan refused `03 LINE PLUS 1 OCCURS 3 TIMES.` over a subordinate `05 COLUMN 1`,
    which is GR10c and conforming source.
  - **SR26 is a rule over PLACED ITEMS, not a measured span.** The replay gives every line and every printable item the
    repetitions it lies in (`ReportRepetition`: the repeating entry, its clause, the ordinal), and the ARRANGEMENT screens below
    ask SR26 of the items of two consecutive repetitions where they lie. A repetition may therefore interleave with the next,
    on a line (STEP 1 over columns 1 and 10) and down the page (STEP 1 over LINE PLUS 1 and LINE PLUS 3), and is refused only
    where the two share a column or a line. The engine holds the lines of a group until the group has ended, so interleaved
    lines are written in the order of the page.
  - **No residue on either axis.** `COBOL0899 report-occurs-in-group` and `report-multiple-line` are
    RETIRED, never to be reallocated.
- **A CONTROL-clause OPERAND is a written reference, and there is ONE of it** (`ReportControlRef` — name +
  IN/OF qualifiers + the reference modification, captured by the one helper `ControlOperandRef`). THREE clauses
  write such an operand and all three permit the ref-mod with the same integer-literal restriction: the CONTROL
  clause (§2023:13.18.16.3 SR4), a TYPE CH/CF operand (§2023:13.18.57.3 SR10) and `SUM … RESET ON` (§2023:13.18.54.3 SR8). SR10
  and SR8 then ask the SAME question — "the same as one of the operands of the CONTROL clause" — which is
  `ControlLevelOf`, one comparison over the whole written reference. It has to be the written reference and not
  the resolved item, because §2023:13.18.16.3 SR6's second sentence lets two operands "refer to the same physical data
  item or to overlapping data items"; `CONTROLS ARE CX(1:3) CX(4:3)` is the legal shape that proves it.
  A ref-modded operand is emitted through `RefModBinder.ResolveItemRefMod` — the SAME ref-mod view builder
  the procedure division uses (`RefModView`), reached by item instead of by parse context — so §2023:13.18.16.4 GR3's
  prior control is the §2023:8.4.3.3.4 GR5 unique data item, the SLICE. §2023:13.18.16.3's operand rules are all screened
  in one place: SR2 (asked only after resolution fails — a name also in ordinary storage resolves there), SR3,
  SR4, SR5, SR6, SR7 and the subscript that SR3 + §2023:8.4.2.3.3 SR2 leave no legal spelling for — at COBOL-2002 alone the
  operand MAY be subscripted (§2002:5.1.3; §2002:13.16.15.2 SR3 says only "may be qualified", and §2014:13.18.16.2 SR3 added the ban),
  so `ReportControlRef` carries the written subscripts as the control's identity (`ReportControlRef.Subscript`,
  `SubscriptedClauseOperand.Control`), `ReportResolver` resolves them to the occurrence they name (`DataNameOccurrences.ResolveClauseOccurrence`,
  any subscript form, docs/conformance/3/D-CLAUSE-SUBSCRIPT.md) and `PlaceTablePass` builds the prior control's place of that occurrence
  (`PlaceTable.OccurrenceOf`). A subscript read at run time is HELD (`ReportControlModel.Held`): the place reads a field the engine's
  identification assigns (`CobolReport.SetControlIdentification`) as the first act of each GENERATE and TERMINATE, so the save, the
  test, the GR4a swap and the restore address one element (§2002:13.16.15.3 GR3, GR4a; §2002:14.8.42.3 GR3); §2023:8.4.3.3.3 SR1 on a
  ref-modded operand reuses `RefModExclusion`, the one SR1 reader, so `CX(1:3)` and `CX(4:3)` are two operands and
  each break is sensed on its own slice.
- **A SUM clause OPERAND is a written reference too, and its VALUE is bound in the PROCEDURE phase**
  (`ReportSumAddend` — the `dataReference` parse context + base name + qualifiers, captured by the one helper
  `SumAddendRef`). §2023:13.18.54.3 SR1 makes *identifier-1* an addend and §2023:8.4.3.1.2 Format 2
  makes an identifier a *qualified-data-name-with-subscripts*, so the SUBSCRIPT is part of the operand — and a
  subscript may be an integer literal, an index-name or an arithmetic expression (§2023:8.4.2.3), none of which has
  a value in the data division. The addend is therefore bound in `ReportWriterBinder.BindReportGroupClauses`
  through the ONE `ArithmeticExpressionBinder.BindExpr` (the `PRESENT WHEN` / `VARYING` precedent) and rendered by the ONE
  `NumericRenderer`; `ReferenceResolver` does the subscript arithmetic exactly as it does for a procedure-division
  reference. The arm choice is made once, in `ResolveSumAddend`: SR4's *data-name-1* (a report-section item —
  a rolled total, GR6 — and SR4 g)'s cross-report spelling of it) is resolved by `ResolveRolledAddend` (the
  "ROLLED TOTAL" bullet below), and SR5's *identifier-1* is screened for BOTH
  halves of its sentence — resolution outside the report section AND the CATEGORY (**COBOL2045**), which
  also refuses every reference-modified spelling, since §2023:8.4.3.3.4 GR6c makes a ref-mod's unique data item
  alphanumeric and SR5 requires a numeric one. `UPON data-name-2` (SR7) is captured by `UponDetailRef` and
  resolved through the report-group funnel — it "shall be the name of a detail" and "may be qualified only by a
  report-name" (**COBOL2046**); from 2002 a detail of ANOTHER report is legal (below 2002 it is refused, and the
  name still resolves across the unit, so a name two reports share stays ambiguous (§1985:IV.4.3.8.1 SRL2.1), and the detail it finds must be the SUM's own report's: §1985:XIII.3.19.3 SR2), and because GR7 c) 2) accumulates on a
  GENERATE run against THAT report's engine the addition registers there (`ReportDetailRef.Owner`,
  `CobolReport.AddGenerateTrigger`). **ONE counter per ENTRY** (GR1) however many times the SUM keyword
  appears (SR1): the grammar's `reportSumClause` is the repeated `reportSumGroup` followed by the clause's ONE RESET
  phrase and ONE rounded-phrase (§2023:13.18.54.2 — the outer brace closes after the UPON phrase), and
  each group becomes a `ReportSumTerm` with its OWN UPON list, emitted as one `AddSumTerm` call with one addition per addend: GR9 has several addends "summed separately", so each is
  tested for size error (GR3) and lands in a total of its own (in the counter itself at 1985). A phrase written
  BETWEEN two SUM groups ends the clause, so the entry carries a second `reportSumClause`, which
  `ScreenReportEntryClausePresence` refuses (COBOL1559). The entry's PICTURE is screened once, from the site that
  analyses it (`ScreenReportEntryPicture`): the digit-position limit of §2023:13.18.40.3 SR14 through the data division's
  own `ScreenPictureDigitCapacity` and §2023:13.18.54.3 SR2 through `MoveTable16.NumericSenderRefusal`
  (COBOL2750; docs/CONFORMANCE.md, the integer-row determination). A subscript in any report entry clause is asked
  once per written entry by `ScreenReportSubscripts` (§2023:8.4.2.3.3 SR8, COBOL2751): `SubscriptWordsOfReference` reads
  the words of a reference's subscript lists, and a report section item that is not a
  counter is the SUM expression's / SOURCE's own section rule (`ReportSectionNameIn`). `SUM OF` — the format's optional word, §2023:8.3.2.4.3 — parses.
  ⛔ The SOURCE clause's identifier-1 (§2023:13.18.53) is the SAME mechanism's other arm and IS converted: it is kept as its written reference (`FieldReferenceSource`) and bound in the procedure phase by the ONE
  operand binder a MOVE's sending operand takes (`OperandBinder.FieldOperand`), which is §2023:13.18.53.4 GR1's
  "sending operand of an implicit MOVE statement" said as code. That binder already knows every shape an
  identifier can take, so a subscript, a reference modification, a LINE-/PAGE-COUNTER of this or another report, a
  sum counter of the current report (`ReferenceResolver.ReportSite` narrows its candidates to the current report,
  §2023:13.18.53.3 SR4), a VARYING counter in scope and a constant-name need no arm of their own.
  SOURCE has no `KeyReference` caller; the RD CODE clause's
  identifier-1 (§2023:13.18.12.2) keeps the whole written reference the same way and asks the key helper only for the
  BASE item its SR2 screen is about (`ResolveReportCode`).
- **ONE OPERAND PRODUCTION FOR BOTH VALUE CLAUSES, AND THE BINDER DECIDES THE FORM**.
  §2023:13.18.53.2 and §2023:13.18.54.2 print the SAME operand brace — `{ identifier-1 | arithmetic-expression-1 }`, SUM
  adding *data-name-1*, itself an identifier — and both close with `[ rounded-phrase ]`. The grammar therefore
  has ONE `reportValueOperand : arithmeticExpression`, referenced by `reportSourceClause` and `reportSumClause`,
  and ONE `roundedPhrase?` on each (the shared §2023:14.7.4 production, so the 2014 `MODE IS` gate rides along with
  no report-local rule). `ReportOperandBinder.IdentifierOperandOf` is the ONE classifier (over the one sole-operand descent
  `SoleOperand.DataRef`): a tree that is exactly one `dataReference` NOT naming a constant is the identifier form
  (§2023:13.18.53.4 GR1's implicit MOVE / §2023:13.18.54.4 GR3's implicit ADD) — a bare constant-name is no identifier but
  arithmetic-expression-1 with one operand (§2023:13.10.3 SR2 with §2023:8.8.1.1), so a numeric constant is a
  SOURCE operand and an alphanumeric one is §2023:8.8.1.1's / SR3's refusal;
  anything else, and any operand under the clause's ROUNDED phrase (§2023:13.18.53.3 SR5 — "it is considered to be an
  arithmetic-expression"), is `FieldComputeSource` / an expression `ReportSumAddend`, bound in the PROCEDURE
  phase through the ONE `ArithmeticExpressionBinder.BindExpr` and rendered into GR2's implicit COMPUTE. The screens are
  each clause's own: **COBOL2141** (§2023:13.18.53.3 SR3 — the entry shall be numeric or numeric-edited),
  **COBOL2142** (SR7 — a multi-operand clause containing an expression parenthesizes EVERY operand; enforced,
  never inferred from the greedy parse), **COBOL2143** (§2023:13.18.54.3 SR3 — SUM's ROUNDED needs a COLUMN
  clause) and **COBOL2144** (the SECTION rules, which differ by clause and are screened by the one walk
  `ReportSectionNameIn`: SOURCE's SR4 admits a report counter or a sum counter of the CURRENT report, SUM's SR6
  admits nothing of the report section at all).
  ⚠ **DETERMINATION — what the SUM clause's ROUNDED phrase rounds.** §2023:13.18.54.4 GR4 ("the content of the sum
  counter is computed according to the general rules for the COMPUTE statement with the ROUNDED phrase") is read
  as governing GR3's ACCUMULATION of each addend into the counter. The rejected reading — that it governs GR4's
  subsequent MOVE of the counter to the printable item — makes the phrase provably dead, because GR1 derives the
  counter's integral AND fractional digits from that item's own PICTURE, so that transfer is always
  scale-identical. The mode reaches the accumulation through `NumericRenderer.Align`'s one optional parameter.
  ⛔ **The implicit COMPUTE's mode reaches EVERY printable-item category**:
  `ElementaryMoveConverter.Convert` threads it into the numeric store, the numeric-edited landing (a native sender whose
  fraction the item drops takes `NumericRenderer.EditedLandingNode` with the mode, because the formatter's own alignment
  only truncates; `SOURCE IS WS-F ROUNDED` printed 1.55 as 1 into Z9) and the floating-point edited store
  (`NumericMove.EditedFloat` with the mode, never the MOVE's truncation). **ROUNDED MODE IS PROHIBITED** (§2023:14.7.4.3
  rule 7 — "the content of the resultant identifier is unchanged") is kept by the ONE rule-7 catch the arithmetic
  statements use (`SizeErrorScope.ProhibitedInexactKeep`, called from `ReportLineEmitter.FieldImage`): while
  the presenting statement does not enable EC-SIZE-TRUNCATION, the item's image is formed inside that try over a
  local holding the item's unchanged content, which is SPACES — a printable item is a horizontal division of a line
  composed afresh from a space-filled buffer each presentation, its value "determined solely by a SOURCE, SUM, or
  VALUE clause" (§2023:13.8.6.2.3) — and the presentation continues (CONFORMANCE.md DOC-A.1-70). Goldens
  `13.18.53-SOURCE/pb3990_report_source_prohibited_keeps_the_item`, `pb8252_report_source_prohibited_past_the_item` (a value
  farther from zero than the item permits) and `pb3990_report_source_rounded_edited`.
  ⛔ **THE PRESENTING STATEMENT'S TURN STATE GOVERNS THE COMPOSE'S ARITHMETIC**. §2023:7.3.25.4 GR6 enables
  checking "for the procedure division statements and procedure division headers that follow in the compilation
  group", so a TURN at the REPORT SECTION entry enables nothing there, and §2023:14.7.5 names GENERATE among the statements
  whose execution the size error condition "may occur as a result of": the implicit COMPUTE, the PRESENT WHEN
  conditions (§2023:13.18.41.4 GR2) and the VARYING FROM/BY expressions (§2023:13.18.64.4 GR3) are evaluated as part of the
  GENERATE or TERMINATE that presents the group, and that statement's EC-SIZE enablement decides them. One compose
  serves every presenting statement, so the state travels at run time, through the one checking scope a statement
  guard opens, as ONE FLAG PER SIZE CONDITION NAME (§2023:14.6.13.1.1 NOTE 3: a condition is set to exist
  "only if checking for that condition is enabled" — a family flag raised EC-SIZE-OVERFLOW from a PRESENT WHEN under
  EC-SIZE-TRUNCATION checking alone): the run-time twins of `EcState.EnabledChecks`, one row of `EcState.SizeCheckRows`
  each — a GENERATE or TERMINATE whose line enables EC-SIZE-OVERFLOW sets `CheckedCondition.SizeOverflow`,
  EC-SIZE-UNDERFLOW `SizeUnderflow`, EC-SIZE-TRUNCATION `SizeTruncation`, around its engine call
  (`ReportWriterEmitter.EmitPresenting` → `CheckingScopeEmitter.GateScope`, so a USE BEFORE REPORTING procedure the engine
  runs starts from its own baseline). `ExceptionEngine.SizeChecksEnabled` reads them back as the `SizeChecks` value the
  checked operators take.
  (1) **The checked kernels** (§2023:14.7.5 no-phrase rule 3): each numeric render the compose or the presence probe makes is
  rendered twice — as no statement's checking, and under `EcState.ComposeSizeChecking`, where every receiver-less
  render takes the checked operators exactly as inside a statement with EC-SIZE checking, but handing each the
  presenting statement's enablement AT RUN TIME (`NumericRenderer.RangeChecks` → `ExceptionEngine.SizeChecksEnabled`,
  and `NumericRenderer.CheckedFlag` → `IsChecked(CheckedCondition.SizeTruncation)`) — and `ReportClauseEmitter.UnderPresentingChecking`
  selects on `SizeChecksEnabled != SizeChecks.None`; two equal renders (nothing arithmetic in them) emit once. So an
  intermediate past its range raises EC-SIZE-OVERFLOW under EC-SIZE-OVERFLOW checking alone (not only under EC-SIZE-TRUNCATION) and ONLY there: a range condition whose checking the
  presenting statement does not enable takes the not-enabled disposition, the IEEE value (DOC-A.1-70, DOC-A.1-179).
  (2) **The raising final transfer** (no-phrase rule 4, §2023:14.7.4.3 GR7): per implicit COMPUTE, under
  `CheckedCondition.SizeTruncation` (`ElementaryMoveConverter.Convert`'s `raiseOnSizeError`, rendered with the checked
  kernels: each numeric arm's checked landing and Try store, a failed store thrown as EC-SIZE-TRUNCATION —
  `FixedPointStore.StoreOrRaise`, and for an edited item `ElementaryMoveConverter`'s raising image over the Try format), and the checking-off transfer otherwise (the low-order
  digits, DOC-A.1-70, or the rule-7 keep). Each raise leaves the compose for the presenting statement's guard, which
  catches the condition because the same line enables it (§2023:14.6.13.1.3). A compilation group that uses no exception
  checking emits only the plain render (`EcState.Active`, the zero-scaffolding gate). Goldens
  `13.18.53-SOURCE/pb4031_report_source_size_checking` (2002+, numeric and numeric-edited items, GENERATE and
  TERMINATE, the TURN in force at each), `pb4031_report_overflow_checking` (2002+, EC-SIZE-OVERFLOW alone: a SOURCE
  expression, a PRESENT WHEN condition, a VARYING BY expression, and a truncation that stays unraised) and
  `pb4031_report_source_prohibited_checked` (2014+),
  `pb4092_report_compose_per_name` (2002+, one name enabled at a time: a PRESENT WHEN under EC-SIZE-TRUNCATION alone
  prints, a truncating SOURCE under EC-SIZE-OVERFLOW alone prints its low-order digits, and each enabled name raises).
- **THE SUM COUNTER IS A PLACE, AND ITS IDENTITY IS ITS ENTRY**. §2023:13.18.54.4 GR1 gives
  EACH entry its own counter, so `ReportSumModel.Id` is the entry's ORDINAL in its report description and the
  engine holds the counters in a `List<SumEntry>` indexed by it; GR5's data-name rides alongside as
  `ReportSumModel.Name`. (Keyed by the name, two entries legally sharing a data-name would share one counter and the
  second registration would destroy the first — `0022  0022` printed where the standard owes `0011  0022`.) GR5 also puts that name in the source element's name space, because
  GR12 permits procedure division statements to "alter the content of sum counters" and altering presupposes
  referencing: the symbol table's sum counters (name → EVERY counter carrying it, a list because the collision is legal
  to DECLARE; `SymbolTable.IdentifySumCounter`, behind the `FilesResolved` watermark, docs/rearchitecture/
  DESIGN-listing.md section 6.7.1) feed `CounterResolver.SumCounterFor`, which builds a `ReportSumCounterPlace` — the CAPACITY /
  DEBUG register pattern, a VIEW over engine state whose read and write `PlaceTree` maps to
  `CobolReport.SumImage` / `SetSumImage` (the counter's character image under its GR1 profile: the register is
  IMAGE-CARRIED, `StorageFormPass` gives it `StorageForm.CharImage`). Because it is a Place, every verb reaches it through the machinery it
  already has, receiving side included; there is no read-only sum-counter reference, and the compose of
  a SUM entry's printable face goes through the same place (which is what GR4's "moved, according to the
  general rules of the MOVE statement" asks for). An ambiguous or mis-qualified reference is **COBOL2145** —
  and a counter is ONE CANDIDATE AMONG ALL THE DATA-NAMES OF ITS SPELLING: `SumCounterFamilyFor`
  counts the counters together with the ordinary data items the written qualifiers reach in the same source element
  (`SymbolTable.IdentifyDataName`, the ordinary lookup's own method), so an unqualified `TOT-N` that names a sum counter AND a WORKING-STORAGE item is
  ambiguous (§2023:8.4.2.2.3 SR1) instead of silently binding the counter, and `TOT-N OF group` / `TOT-N OF report-name`
  tell them apart;
  the counter's own profile (§2023:13.18.54.4 GR1 — signed, digits from the entry's PICTURE) is
  `PicInfo.SumCounterItem`, emitted beside the printable items' `NumProfile`s. **Its usage is DISPLAY** (the implementor's choice, GR1 states none — CONFORMANCE.md A.4.11): a signed `S9(n)V9(m)` DISPLAY
  item, trailing overpunch, so §2023:8.4.3.3.3 SR1 admits a reference modifier (`CF-T (1:2)`, after the subscripts of a
  repeating counter — `CounterResolver.SumCounterFor` runs the same `ReadScreenedRefMod` / `RefModView` tail every
  identifier does, and the view is the counter's `NumericImagePlace` character image) and every size consumer
  (FUNCTION LENGTH) reads the digit count. A view over engine state answers `Place.OwnsStorageCell` false, so no
  image-backing fact (`DataBindState.ImageForcedItems`) is ever recorded for its register item.
- **EVERY OTHER REPORT SECTION NAME IS A REFUSED REFERENCE, NOT AN UNDEFINED ONE**. §2023:13.8.6.2.3
  admits two accesses to a report item outside the report section — a sum counter in the procedure division, a DETAIL
  group by GENERATE — and §2023:13.15.3 SR7 closes the list for an entry's data-name ("shall not be referenced in any other
  way"). A printable item, a group entry or a report group is in no name table the ordinary lookup reads, so a reference
  to one fell to the "not defined" verdict, false about a name the report section declares. `ReportModel.NamedEntries`
  (every written entry with a data-name, its qualification innermost first, whether it holds a SUM clause) feeds
  the symbol table's `EntriesNamed` (answered as facts, `Declarations.ReportEntriesNamed`, reached as `SymbolTable.Declared`) — the visible reports
  (own and GLOBAL containers', nearest source element, §2023:8.4.6.2.1 GR3) under the ONE §2023:8.4.2.2.3 SR4 `QualifierChains.QualifierWalk`,
  report-name last — and `ReportItemReferences.ReportEntryReferenceRefused`
  reports **COBOL5092**. Three arms ask it before they say "not defined" (or "nothing described"):
  `NameResolution.ReportUnidentified` (every procedure division identifier), the data-division OCCURS … DEPENDING ON lookup,
  and `DataNameOperands.ResolveClauseOperand`, the one resolver of every file clause's data-name operand (FILE STATUS, RELATIVE KEY,
  LINAGE, APPLY COMMIT, VALUE OF, PADDING CHARACTER, RECORD … DEPENDING ON, ASSIGN … USING and RECORD KEY / ALTERNATE RECORD KEY with their SOURCE operands, which would otherwise draw SR7's COBOL1810 or SR2's
  COBOL0863 "references nothing described"); `ReportItemReferenceTests.EveryUndefinedNameArm_AsksTheOneRefusal` names each arm
  by member. A report
  section clause whose operand names an entry breaks §2023:13.15.3 SR7 ("The data-name shall not be referenced in any other
  way"), not §2023:13.8.6.2.3: an RD's OCCURS … DEPENDING ON (`ResolveClauseOperand`'s `inReportSection` arm) and the RD CODE
  clause (`ResolveReportCode`) ask the same refusal with `inReportSection`, which words the position by SR7 alone; a SOURCE operand keeps its own rule (`ReportSectionNameIn`, §2023:13.18.53.3 SR4, COBOL2144), a CONTROL operand
  §2023:13.18.16.3 SR2's and a PRESENT WHEN condition §2023:13.15.3 SR16's (COBOL1559). A clause refused in the data phase is not
  bound again in the procedure phase (`ReportPresentWhen.Refused`; a CODE operand binds only once its base item
  resolved), so each reference draws one verdict.
  **COBOL-85 has no section rule**: §2023:13.8.6.2.3 is ISO/IEC 1989:2002's (§2002:13.7.5.1.3), and
  §1985:XIII.3.9.3 SR10d ("Data-name-1 may be referenced only if the entry defines a sum counter") limits only which
  entry a reference names: an elementary (format 3) entry's; a level 1 (format 1) entry's data-name serves only the uses
  SR5 lists and a group (format 2) entry's only qualifies a sum counter (SR7), so the refusal cites the rule of the entry's
  format (`ReportEntry.Format`, `ReportEntryFormat`). So below 2002 the data-division OCCURS … DEPENDING ON lookup and `ResolveClauseOperand` (outside
  the report section) ask `ReportNames.SumCounterOperand85` (worded by `ReportItemReferences.SumCounterOperand85`) before the refusal: a reference that names one
  non-repeating sum counter resolves to the counter's register (`ReportSumFamily.Register`), whose place the ONE place
  builder answers as the counter's `ReportSumCounterPlace` (`IPlaceFacts.SumCounterPlaceOf`; the place table holds the
  registers, `DataForests.SumCounterRegisters`), and the clause's own rules judge it — an ODO object is an integer, a LINAGE
  or RECORD DEPENDING operand must be unsigned and the register is signed (`PicInfo.SumCounterItem`). The refusal of a
  non-counter entry cites SR10d at 85. The name is found by the ONE sum-counter lookup a procedure-division reference uses,
  the symbol table's `SumCountersNamed` (the qualifier walk, then the nearest declaring program, §1985:X.1.3.8.2 GR3a), so a nested
  program's own counter hides its container's GLOBAL one; and the register's report is sought among every report the unit
  can name (`ReportScope.Visible`), so a container's GLOBAL counter is placed through the `__outer` chain.
  **The ambiguity among data items is told first**: a reference that reaches SEVERAL data items breaks
  §2023:8.4.2.2.3 SR1 whether or not a report entry spells the same. **A report entry takes part in §2023:8.4.6.2.1 GR3 with the
  data items, in the lookup itself**: `SymbolTable.NearestDeclaringData` and
  `NearestDeclaringConditions`, the narrowings of a qualified data-name or condition-name set (asked by
  `SymbolTable.DataNameCandidates`, both arms of a data-name, and `SymbolTable.IdentifyConditionName`; `NearerNameHides`
  asks the same for every other class), keep the survivors of the
  nearest declaring source element and leave NONE when the one resolver of §1985:X.1.3.8.2 GR1's set, `NameSet.NearestInNameSet`,
 finds a report entry of a nearer one that the written qualifiers reach — "if the name
  is declared in source element B, the item in source element B is the referenced item" (3) a)), however many farther
  GLOBAL data items spell the same, and whether there is one of them (`FILE STATUS IS PV`, `MOVE PV TO W`) or several.
  The callers then meet an unidentified reference, and `ReportEntryReferenceRefused` names the entry (COBOL5092). The
  data items an arm passes it are therefore already the ones that rank with the report entries, and several of them
  (`dataItems.Count > 1`) are the ambiguity (COBOL1639; in the procedure division its text counts the report entries of
  the data items' source element, `ReportEntriesInTierOf`); this holds in all five arms (a contained program's own FILE
  STATUS, ASSIGN USING, RECORD KEY and OCCURS DEPENDING ON reach a container's GLOBAL data items;
  `pb3766-contained-*-nearer-report-entry-hides-global-data-items`, `pb4196-contained-*`). A qualifier that reaches only
  the container's item (`PV OF G1`) and a nearer data item against a farther GLOBAL report entry keep their answers.
  **A contained program sees its containers' GLOBAL reports from the end of its own declaration half**: `InheritStep.Seed` OFFERS them (`InheritedGlobals.Reports`, nearest container first) and
  `ReportSectionBinder.InheritContainerReports` inherits them at the end of `BindDeclarations`, before `BindResolve`, so the
  contained program's own FILE STATUS / ODO / ASSIGN USING / RECORD KEY find a container's GLOBAL report item too.
- **A REPEATING ENTRY'S SUM COUNTER IS A TABLE, ONE COUNTER PER OCCURRENCE**. §2023:13.18.54.4 GR8a
  adds each occurrence of a repeating addend "into the corresponding occurrence of the sum counter", GR10 speaks of
  "the corresponding sum counter" of an absent occurrence, and all three §2023:13.15.4 GR3 repetition vehicles are OCCURS
  levels — the OCCURS clause itself, the multiple LINE clause (§2023:13.18.35.4 GR9) and the multiple COLUMN clause
  (§2023:13.18.14.4 GR12: "functionally equivalent to a COLUMN clause with a single operand, together with a simple OCCURS
  clause"). So a SUM entry is a `ReportSumFamily` — its name, its ONE register, scale and qualification — and its
  occurrences are `ReportSumModel`s. `ReportOperandBinder.SumFamilyOf` creates the family at the entry's FIRST replay and
  RESERVES its counter-id block there: the extents are the enclosing repetitions' counts (`ReportGroupBuild.Repetitions`,
  outermost first) then the entry's own multiple COLUMN count (§2023:13.18.14.3 SR10a keeps OCCURS out of that entry),
  and an occurrence's id is `BaseId` + its row-major coordinate (`ReportSumFamily.IdAt`). The block has to be
  reserved because the replay binds siblings between repetitions (A0 B0 A1 B1), so binding order is not id order;
  `SealSumCounters` sorts `ReportModel.Sums` into id order after the RD is bound and throws if a reserved id has no
  counter (a binder defect — every repetition is bound). A multiple COLUMN SUM entry binds one counter per operand
  and its printable field's `Sources` pair them with the repetitions through `SourceAt`, exactly as a multi-operand
  SOURCE does — the single-register model this replaced shared ONE counter among the entry's printable items.
  **The reference side is the ordinary table machinery**: the family register carries a synthetic ancestor per
  enclosing repetition with `Occurs` = its extent (and its own `Occurs` = the COLUMN count), so
  `CounterResolver.SumCounterFor` reads the written subscripts through the ONE `ReadSubscripts` (§2023:8.4.2.3.3 SR3
  count, SR5 "Each table element reference shall be subscripted" — an unsubscripted `CF-U` of a multiple COLUMN
  entry is now COBOL2270, SR4 index-name association) and the table(ALL) intrinsic argument reads the levels and
  their counts off the family (`IntrinsicArgumentBinder.TryBindAllArgument` asks `SumCounterFamilyFor` first, in
  `Resolve`'s order; `CounterResolver.SumCounterOccurrenceCount` ranges a DEPENDING level over §2023:13.18.38.4 GR13's
  count — §2023:15.3: "the range of values is determined by the object of the OCCURS DEPENDING ON clause" — as
  `AllCount.ReportDepending`, the ONE GR13 count the per-repetition presence test also renders, evaluated by
  `CobolReport.DependingCount`; it is not the data division's clamp with EC-BOUND-ODO). The place (`ReportSumCounterPlace.Subscripts`) carries the rendered subscripts; the renderer
  addresses the counter through the ONE `PlaceTree` family address (`PlaceTreeRegisters.cs`'s `SumFamily`) — the id, the
  extents and the subscripts as `ReadOnlySpan` `SpanInit`s (no allocation), passed to `CobolReport.SumImage` / `SetSumImage` — and
  `SumCounters.SumOccurrence` turns them into the occurrence's id, testing each level on its own and raising
  §2023:8.4.2.3.4 GR2's EC-BOUND-SUBSCRIPT for one out of range (checking off: the read is zero and the store is
  discarded, the twin of an ordinary table's scratch occurrence). The printable face and the engine's
  registrations keep addressing a counter by its id. An addend that is itself a repeating REPORT item (GR8 a)/b),
  the rolled total) maps its occurrences onto the counter's by those same levels — the next bullet.
- **A ROLLED TOTAL — a SUM clause's data-name-1 — IS AN ADDITION REGISTERED WITH THE GROUP THAT CONTAINS ITS ADDEND**.
 §2023:13.18.54.4 GR6 gives data-name-1 one value, by what its entry carries — "the corresponding sum
  counter" for an entry that contains a SUM clause, else "the operand of the SOURCE or VALUE clause" — and GR7 a)/b)
  say WHEN it is added: "when the report group description containing data-name-1 is processed", i.e. before the
  group's lines are printed, whether or not anything prints (a SUPPRESSed or dummy group is still processed:
  `BeginGroup` is the one prologue, §2023:14.9.45.4 — SUPPRESS "does not inhibit sum accumulation"). The ENTRY is therefore
  the unit: `ReportEntryFamily` (the written entry — name, qualification hierarchy, group, report and the repetition
  geometry a sum counter always had; `ReportSumFamily` and the new `ReportSourceFamily` derive from it) with one
  `ReportItemOccurrence` per replay and per operand of its own multiple COLUMN clause, each carrying its coordinates,
  its SUM counter occurrence or its SOURCE/VALUE operand, and the FULL presence chain GR11 asks ("declared to be absent
  as a result of a PRESENT WHEN clause or an OCCURS clause with the DEPENDING phrase"). An UNPRINTABLE SOURCE entry
  (no COLUMN, §2023:13.18.53.4 GR3) has an occurrence too — it prints nothing, but a SUM clause may still name it.
  `ResolveRolledAddend` resolves the written name once (the qualifiers consumed against each entry's hierarchy, the
  report-name last — SR4 g) is the same arm, not a second one), screens it once per WRITTEN addend (SR4: a numeric item
  with a value, unsubscripted — COBOL2730; a) no UPON; b)/c)/d) the levels of repetition, `RolledRepetitionFault`;
  these are the 2002 data-name-1 rules, and `DialectBehavior.SumDataNameRules` (VCR row 7.89) puts the
  1985 rule in their place below 2002: §1985:XIII.3.19.3 SR1 asks a SUM operand of the report section to be a sum counter
  (a SOURCE or VALUE entry is COBOL6764) of the same report (another report's is COBOL2731), and a non-repeating counter
  of the SUM entry's own group is the crossfoot of §1985:XIII.3.19.4 GR9a, so the same-group arm of b) asks nothing;
  f) the report-type pairing, COBOL2731, within one report only; e) the chain terminates, `ScreenRolledChains` over
  every report, from 2002 only: at 1985 a self or mutual reference within a group is legal, see below) and then maps per COUNTER OCCURRENCE (GR8): the INNERMOST levels of the addend and the counter are the
  same levels (SR4 d) — "in order beginning with the lowest level of nesting"), so an addend occurrence belongs to the
  counter occurrence whose coordinates equal its own innermost ones, and its outer levels are the "complete table"
  GR8 b) totals; a non-repeating addend belongs to every counter occurrence. The addition is registered, once per
  (counter occurrence, addend occurrence), with the report GROUP that contains the addend — `CobolReport.AddRolled`
  on the counter's engine, stored on the source group (`ReportGroup.Rolled`), because the two may belong to
  DIFFERENT reports — and performed by that group's prologue (`BeginGroup` → `ApplyRolled`, on an OR PAGE
  reprint as at every other printing, docs/conformance/3/D-RW-OR-PAGE-REPEATED-HEADING.md). The prologue performs the group's OWN counter arithmetic (crossfoot and
  roll forward: the addend is a counter of the group, or the counter is the group's own, `crossFoot`) BEFORE its USE BEFORE
  REPORTING declarative (§1985:XIII.3.20.4 GR10 a)/b)) and a data entry's contribution into ANOTHER group's counter AFTER it,
  so a detail declarative that computes the entry's SOURCE is added as computed. It is the SAME closure a GENERATE-driven term builds
  (`ReportSumEmitter.Addition` — GR3's ADD with ON SIZE ERROR), over a value bound once every report's
  operands are (`ReportWriterBinder.BindRolledValues`: the counter occurrence's content as a `ReportSumCounterPlace`
  read, or the SOURCE/VALUE operand as a number). Registrations are emitted after EVERY engine is constructed
  (`RegisterCrossEngineAdditions`), in the edition's order (`DialectBehavior.SumAdditionsInDependencyOrder`, VCR row
  7.87). From 2002 the ones on one group are put in dependency order, because GR6 requires "the
  additions necessary to compute its value are completed before the adding of the operand". At 1985 a group crossfoots
  counter by counter in the order the counters are defined (§1985:XIII.3.19.4 GR9a), every addend read as it stands
  then, and the counter is written after the last of its crossfoot addends, so a counter that is its own addend adds "the
  initial value of that sum counter at the time of summation"; the group's rolling forward follows
  (§1985:XIII.3.20.4 GR10 a)/b)), an addition per addend. The same list registers
  an UPON on a detail of another report. A term's rolled addends leave its GENERATE-driven addition (GR9 sums addends
  "separately according to the above rules"); the UPON phrase is refused with data-name-1 (SR4 a)). A SOURCE operand
  that names a VARYING counter (§2023:13.18.64.4 GR3) is that occurrence's value, a compose-local when the entry prints,
  so such an addition's closure is a BLOCK that declares the same counter locals for the occurrence it adds, by the
  one `VaryingCounters` the compose uses (`ReportItemOccurrence.CountersNamed`). An identifier-1 addend may be
  SUBSCRIPTED by a counter (§2023:13.18.54.3 SR5 asks only that the item itself be outside the report section; an addend that is
  the counter breaks SR5, an expression with it SR6): each occurrence of the SUM entry has its own sum counter (GR1), so its
  GENERATE-driven addition declares the counters at that occurrence (`ReportSumModel.CountersNamedBy`). A counter whose FROM or
  BY has no value (D-FUNCTION-NOT-ACTIVATED) takes out of the addition the addends that name it, directly or through another
  counter's FROM or BY, and no other (GR9): each counter and each addend is evaluated in a window of its own, and
  `VaryingCounters` hands its readers an answer for each counter that can be without a value (`CounterValues`). A PRESENT
  WHEN condition reads the counters the same way.
- **The FD side**: `FileModel.ReportNames` (the §2023:13.18.46 REPORT clause, captured in `BindFileSection`);
  a report file is an FD with a non-empty list — legally record-less (§2023:9.1.22). `FileModel.RecordClause.Upper`
  is the record's size in ANY of the three RECORD formats (integer-1, integer-3, integer-5; §2023:13.18.43.4 GR6, GR7,
  GR18) and gives the line width (less the CODE); otherwise the width is the widest field
  extent (column + image width − 1) — the §2023:13.18.39.4 GR5 page-width default 999 is a maximum, not a record
  length, and the legacy's hardcoded 132 was arbitrary. A column past the record is cut from the record (Annex
  A.1 159 latitude, CONFORMANCE.md DOC-A.1-159), but `ReportLineImage` keeps the column occupancy EC-REPORT-COLUMN-OVERLAP
  reads up to the PAGE width, so the cut never decides whether the exception is raised.
- **Counters** (§2023:8.4.3.15): `ReportWriterBinder.CounterExpr` intercepts LINE-/PAGE-COUNTER in
  `FieldOperand`/`RefExpr` ahead of name resolution (the LINAGE-COUNTER idiom); the OF/IN `cobolWord` is the report-name
  qualifier. ONE resolution, `CounterResolver.ReportOf`, answers which report a counter names, for both directions and both
  divisions: a qualifier shall name a report description entry (and a counter of a DIFFERENT report is referenced
  exactly so — §2023:8.4.2.2.3 SR9/SR10's third sentence — in the report section and the procedure division alike); in the
  PROCEDURE division an unqualified counter resolves only against a sole report; in the REPORT SECTION an unqualified
  counter "is qualified implicitly by the name of the report in whose report description entry the reference is made"
  (`ReferenceResolver.ReportSite`, fixed in the resolver one RD's clauses bind through). A qualification violation is
  **COBOL2729** (`report-counter-qualification`). `ReferenceResolver.Resolve` early-returns
  for the counter tokens — LOAD-BEARING for the qualified form, where `cobolWord()` is the qualifier and
  would otherwise mis-resolve as a base data-name.
- **Receiving guard**: ALL receiving resolution (MOVE targets, arithmetic resultants ×3, SET targets) goes
  through ONE chokepoint, `ResolveReceiving` — a counter receiver is rejected at bind (LINE-COUNTER illegal
  per §2023:8.4.3.15.3 SR3; PAGE-COUNTER legal-but-staged) instead of being silently dropped by
  `.OfType<Place>()` (the silent-miscompile hazard).
- **PRESENT WHEN chains** (§2023:13.18.41 F1): conditions accumulate down a level-number stack while the flat entry
  list walks — §2023:13.18.41.4 GR2b makes an absent ancestor absent every subordinate "irrespective of any PRESENT
  WHEN clauses they may also contain", so presence = the AND of INDEPENDENT chain conditions. A LINE carries
  the chain 01→line-entry; a printable field the slice strictly BELOW its line entry (the line's own chain
  already gates the whole line); a SUM entry the FULL chain (the GR3g print/reset suppression). Conditions are
  captured as parse contexts at data bind and bound in the procedure phase through the ONE `ConditionBinder`
  (`ReportWriterBinder.BindReportGroupClauses`, memoized per distinct context, called from
  `ProcedureDivisionBinder.BindDeclaredDataClauses` once the procedure-names are collected, so a paragraph or section name
  that qualifies a counter in a clause operand is explained as a procedure-name); VARYING FROM/BY bind the same way through the ONE expression binder.
- **The §2023:13.15.3/§2023:13.18.64.3 SR family = COBOL1559** (`report-group-clause-rule`, one bundled code): SR16 —
  condition-1 shall not reference LINE-/PAGE-COUNTER or a report-section data item (token scan in
  `ResolveReports` — `CheckConditionOperands` — over the PRESENT WHEN clauses the report WRITES, read off
  `ReportModel.WrittenEntries`, never off the bound lines and fields, so an entry that produces no line, field or
  counter is scanned too; the names are the report-section-EXCLUSIVE ones of EVERY report description, each
  written entry's data-name — a name also in ordinary storage resolves there and is exempt); SR17 — GROUP INDICATE ⊥ PRESENT WHEN in one entry; VARYING SR1 — the entry needs OCCURS / multiple
  LINE / multiple COLUMN — all three LIVE vehicles;
  SR2 — the counter shall not be defined elsewhere (a name twice in one entry or a name an enclosing entry defines,
  `ScreenReportVaryingClauses`, once per written entry; a data item, report section entry, constant, record key or CAPACITY
  register, `ResolveReports` through `SymbolTable.DefinedElsewhere`; a word of any other type, COBOL2692 at the declaration
  funnel, which the counter and every report group entry's data-name are announced through, §2023:8.3.2.2); SR3 —
  the counter shall not appear in its own FROM. A counter named in SOURCE, a subscript, FROM or BY resolves through
  the symbol table with `ReferenceResolver.ReportSite` as its site (§2023:13.18.64.4 GR4 NOTE; see the VARYING bullet above).
- **The §2023:13.15.3 CLAUSE-PRESENCE family = COBOL2247** (`report-entry-clause-presence`, one bundled code),
  screened by `ScreenReportEntryClausePresence` ONCE per written entry over the flat RD entry
  array, before the walk — the `ScreenReportLineNesting` shape, so a §2023:13.18.38 format 3 replay cannot
  multiply it. An entry is ELEMENTARY when the entry after it is not subordinate to it (§2023:13.15.4 GR1). SR10 —
  an elementary entry with a COLUMN clause also contains a SOURCE, VALUE or SUM clause; SR11 — PICTURE,
  COLUMN, SOURCE, VALUE, SUM and GROUP INDICATE only in an elementary entry; SR13 — an elementary VALUE entry
  has a COLUMN clause; SR15 — BLANK WHEN ZERO / JUSTIFIED need a COLUMN clause; **SR5** — the TYPE clause only in,
  and in every, level 1 entry (`BindGroupType` runs for level 1 alone, so a stray TYPE never retypes its group); **SR9 / §2023:13.18.14.3 SR3** — a COLUMN entry has a LINE clause of its own or an ancestor that does,
  read off the level hierarchy by `SubordinateToLineClause` (never off the line the build last opened — a COLUMN
  entry that is a sibling of a LINE subtree does not inherit it); **SR12** — a PICTURE in every
  elementary SOURCE or SUM entry, printable or not; and SR14's VALUE-only entry with no implied picture, in the
  binder's PICTURE arm (the two former COBOL0899 descriptors `report-column-without-line` and
  `report-item-missing-picture` are folded into this code). **§2023:13.15.4 GR2's BLANK WHEN ZERO and JUSTIFIED subject
  rules** (§2023:13.18.8.3 SR1/SR2, §2023:13.18.32.3 SR3) are the data division's `ClauseSubjectRules.BlankWhenZeroViolation` /
  `ClauseSubjectRules.JustifiedViolation` predicates (COBOL2405), asked of the printable item's analysed picture. The same screen carries
  **§2023:13.18.28.3 SR1 = COBOL2519** (`report-group-indicate-placement`): GROUP INDICATE only in a
  DETAIL group (the TYPE read from the level-01 entry through `WrittenGroupKind`, the helper
  `ScreenReportLineClauses` shares), and on an elementary entry only with a COLUMN clause and a SOURCE or VALUE
  clause — the elementary half is SR11's. SR8 is `ScreenReportLineNesting`
  (§2023:13.18.35.3 SR4). ⛔ **The binder never invents an operand**: a printable entry with no SOURCE/VALUE/SUM
  operand left (SR10 refused it, or each written operand was refused at its own clause) produces NO field.
- **Every `data-name-n` operand of the OCCURS clause goes through the ONE capture `ClauseDataName`**
  — format 3's `DEPENDING ON data-name-1` here and the data-division format 2/4 operands
  (`DEPENDING`, `KEY`, `CAPACITY IN`) alike: §2023:13.18.38.3 SR2/SR5/SR31 forbid a subscript, and §2023:8.4.2.2.2
  Format 1 admits IN/OF qualifiers, so a subscripted operand draws COBOL2024 and a qualified one keeps its
  qualifiers. data-name-1 then resolves through `ResolveClauseOperand` (survivor-counting, silent for an
  operand the capture refused). The dropping
  `KeyReference` capture is called only for the named report operands whose own rules permit or screen what it drops.
- **The report FILE is the report writer's alone**. §2023:13.4.5.3 SR8 — "No record description
  entries or constant entries shall be associated with the file description entry for a report file" — is asked
  in the FD loop after the clauses (`DataBinder`, **COBOL2578**). §2023:13.4.5.3 SR9 (= §2023:13.18.46.3 SR3) — the
  file-name "may be referenced in the procedure division only by the USE statement, the WHEN phrase of a PERFORM
  statement, the CLOSE statement, or the OPEN statement with the OUTPUT or EXTEND phrase" — is ONE screen,
  `FileOperandResolution.ScreenReportFileReference` (**COBOL2577**), asked by `ResolveFile` for every statement
  except OPEN and CLOSE (`admitsReportFile`), so a new file statement is refused a report file by construction;
  SORT / MERGE USING-GIVING resolve through `ResolveFile` with their own restatement (§2023:14.9.40.3 SR8, §2023:14.9.24.3
  SR9), WRITE / REWRITE ask it of their record's file (§2023:14.9.51.3 SR12, §2023:14.9.35.3 SR11), and FUNCTION
  EXCEPTION-FILE asks it of its argument. OPEN's INPUT / I-O half stays §2023:14.9.27.3 SR1 (COBOL2371).

## 4. Emission (`Lowering/Verbs/ReportSectionEmitter.cs` and the clause emitters; the statements `Lowering/Verbs/ReportWriterEmitter.cs`)

`ReportSectionEmitter` declares the engines, the profiles and the construction of the groups; each clause has one type: `ReportLineEmitter` (a line's compose method:
COLUMN, SOURCE, VALUE), `ReportPresenceEmitter` (PRESENT WHEN, GROUP INDICATE, OCCURS … DEPENDING), `ReportVaryingEmitter`, `ReportControlEmitter` and `ReportSumEmitter`.
`ReportClauseEmitter` is the one rule of a clause operand's evaluation: its steps, its missing value and the presenting statement's size checking.

- Per report: `private CobolReport __RPT_n` + construction inside `__Activate`'s
  `if (!__reportsConstructed)` block, over a new `ReportState` or the unit's static one, **after** `EmitFileRegistration` — the registration order is load-bearing (§7 hazard 1). Report FDs
  with `Records.Count == 0` register in `EmitFileRegistration` with the report's line width (without this
  the OPEN falls into the keyed-organization else-branch and every report write silently no-ops).
- Per line: `private string __RPT_C_{r}_{g}_{l}()` — a space-filled `ReportLineImage` of LineWidth
  (`__RPT_n.NewLine()`), each field placed at its COLUMN (`__RPT_n.Place`) with the image its own clause
  gives it (`Convert` for a SOURCE operand, the VALUE recipe for a VALUE operand — see §3), taken from
  `ReportFieldModel.SourceAt(rep)` so each repetition of a multiple COLUMN entry gets its own operand. A SOURCE
  identifier-1 arrives as the BOUND OPERAND the one operand binder made of it (`FieldReferenceSource.Value`) and takes
  the same one conversion as every other operand; SOURCE counters/sums/VARYING counters render through `NumericRenderer`
  (`BoundReportCounterRef` / the sum counter's place / `BoundVaryingCounterRef` — one case each; both relation
  conditions and MOVE sources route through the renderer).
- Compose-side 2002 decoration (`EmitFieldPlacements`; the plain '85 shape — one absolute operand,
  unconditional, no VARYING, all-absolute line — keeps its exact single-statement emission): a field's PRESENT WHEN chain and its OCCURS … DEPENDING tests (§2023:13.18.38.4
  GR13 / §2023:13.18.63.4 GR22 — §3's replay) wrap its placements in `if (__RPT_n.IsPresent(g, k))` — its slot of
  the group's presence snapshot (§2023:13.18.41.4 GR2b/GR3f: an absent item places nothing and never
  advances the horizontal counter); the line is a `ReportLineImage` (`__RPT_n.NewLine()`) and every item goes
  through the engine's `Place`, which tests the §2023:13.18.14.4 GR4 column overlap against the line's occupancy and
  the GR5 page width; a multiple COLUMN entry unrolls one `Place` per operand, each with
  its placement's `{ }` block declaring the VARYING counters in scope as `__kv{Uid}` at the closed form
  `FROM + n × BY` of the declaring entry's occurrence `n` (§2023:13.18.64.4 GR3; `Int128`
  locals; FROM/BY land as integers through `CobolReport.VaryingInteger`, which raises GR5's EC-REPORT-VARYING for
  a noninteger value; a BY naming its own entry's counter is the step-by-step form); `int __hc` (emitted only when a
  relative operand exists) realizes the §2023:13.18.14.4 GR7/GR8/GR9 horizontal counter, and `int __raN` the
  §2023:13.18.38.4 GR12 step anchors of this line's repeating entries.
- Construction decoration: a group with a conditioned entry gets `__rg.SetPresence(n, __RPT_P_{r}_{g})` (its
  presence probe, run once per presentation, which evaluates each PRESENT WHEN clause once into a local of its own that
  every slot under the entry reads — GR2); a conditioned line appends its snapshot slot
  to its `ReportGroupLine`, and a conditioned SUM entry appends its slot to `AddSum` (the GR3g reset
  suppression, read from the same snapshot as its printable face). Both parameters are optional —
  unconditioned emission is byte-identical.
- Verbs: `__RPT_n.Initiate()/.Generate("DETAIL-NAME" | null)/.Terminate()`; multi-name statements unroll in
  written order (§2023:14.9.21.4 GR5 / §2023:14.9.46.4 GR4).
- Multi-unit: engine fields are per-instance, the report's state is where its file connector is (§2); the engine's file name is the SAME emit-qualified
  `"PROG::FILE"` name `EmitFileRegistration` registers (the IC114A connector precedent).

## 5. The full §13/§14 RW surface

**Implemented:** PAGE LIMIT geometry + GR3 defaults; RH/PH/CH/DE/CF/PF/RF groups; absolute + relative LINE
(any level); COLUMN/PIC/SOURCE/VALUE/JUSTIFIED/BLANK WHEN ZERO/SIGN printable items, **with the multi-operand
VALUE and SOURCE clauses and the SOURCES/ARE spellings** (§2023:13.18.63.2 format 4 / §2023:13.18.53.2, edition-gated 2002
for the SOURCE forms — `report-multi-source-2002`); SOURCE
LINE-/PAGE-COUNTER; **the arithmetic-expression-1 operand of BOTH value clauses and their ROUNDED phrase**
(§2023:13.18.53.2 / §2023:13.18.54.2 — one shared `reportValueOperand` production, §2023:13.18.53.4 GR2's implicit COMPUTE,
SR3/SR5/SR7 screened, §2023:13.18.54.3 SR3/SR6 screened); **the SUM counter's data-name in
the procedure division's name space** (§2023:13.18.54.4 GR5 + GR12 — read AND altered, `ReportSumCounterPlace`); CONTROL/CONTROLS incl. FINAL (breaks, prior-value CF composition, TERMINATE final
break) — **FINAL only as the FIRST operand, once** (§2023:13.18.16.2 `FINAL [ data-name-1 ] …`, COBOL2421), each RD clause and PAGE phrase at most once (§2023:13.14.2 / §2023:13.18.39.2 with §2023:5.2.6.2 / §2023:5.2.7, COBOL2423, `UnrepeatedElements`), the printable item's SIGN clause screened by §2023:13.18.52.3 SR1/SR2 through the data description entry's own test (COBOL2422) — **and REFERENCE-MODIFIED control operands** (§2023:13.18.16.3 SR4 — the break is sensed on the slice, and the
TYPE CH/CF and SUM RESET ON operands that name the level carry the same ref-mod, §2023:13.18.57.3 SR10 /
§2023:13.18.54.3 SR8); **SUM with SUBSCRIPTED addends** (§2023:13.18.54.3 SR5's identifier-1 is §2023:8.4.3.1.2 Format 2's qualified-data-name-with-subscripts — a literal, index-name or expression subscript, bound in the procedure phase) + UPON (SR7-screened against the report-group funnel) + RESET, the repeated `SUM … UPON …` group into the ONE counter of the entry (SR1 / GR1 / GR7c2) and the `SUM OF` optional word; GROUP INDICATE; summary `GENERATE report-name`; multi-name INITIATE/TERMINATE;
**the four RWCS statement-precondition exception conditions** (EC-FLOW-REPORT §2023:14.9.49.4 GR10,
EC-REPORT-ACTIVE §2023:14.9.21.4 GR2, EC-REPORT-FILE-MODE §2023:14.9.21.4 GR3 / §2023:14.9.27.4 GR7, EC-REPORT-INACTIVE
§2023:14.9.16.4 GR7 and §2023:14.9.46.4 GR1 — the unsuccessful/state-unchanged half unconditional, the raise `>>TURN`-gated);
**SUPPRESS PRINTING** (§2023:14.9.45 — inhibit the current instance's printing/advance/NEXT GROUP/LINE-COUNTER,
NOT the sum accumulation or end-of-group reset; SR1/GR1 bind-resolve the enclosing USE BEFORE REPORTING group,
COBOL1581 on a misplaced SUPPRESS); PD counter references incl. qualified; USE BEFORE REPORTING (Format 2
declaratives); unpaged reports;
**PRESENT WHEN Format 1** (§2023:13.18.41 — any entry level, chain semantics per GR2b, the GR3a–g LINE/COLUMN/SUM
interactions, edition-gated 2002); **VARYING** (§2023:13.18.64 — over any repetition vehicle,
counter-as-SOURCE, per-presentation FROM); **multiple + relative (PLUS) COLUMN** (§2023:13.18.14 F1 incl. the
COL/COLS/COLUMNS/NUMBERS/ARE spellings and the GR7–GR9 horizontal counter); **REPETITION ON BOTH AXES**
 — the §2023:13.18.38 format 3 OCCURS clause horizontally (GR10a/GR10b, GR12a/GR12b) AND vertically
(GR10c/GR10d, GR12c/GR12d) with its SR10/SR16/SR24–SR27 syntax rules, and the **multiple LINE clause**
(§2023:13.18.35.3 SR10, bound as §2023:13.18.35.4 GR9's simple OCCURS, SR4 and SR10 a/b/c/d screened on COBOL2199) —
all three §2023:13.15.4 GR3 vehicles live, edition-gated 2002.

**The RD CODE clause is LIVE (§2023:13.18.12).** `ReportModel.Code` (`ReportCodeModel`: literal-1's characters, or
identifier-1 as the WRITTEN reference, kept the way the SOURCE clause keeps its identifier — a subscripted or
reference-modified identifier is live, its value bound in the procedure phase through the one sending-operand
resolution; a reference-modified one needs integer-literal bounds, CONFORMANCE.md §3) is registered on the engine with
`CobolReport.SetCode(Func<string>)`, and the engine begins every record it writes with the characters in force, a blank
line's record too (GR1; `PageAdvance.PrintLine` keeps the characters with the line they were in force for, so the blank lines that position a line have its code; the
compose returns the line alone, GR2, so the RECORD clause's size is the code PLUS the line — `ReportModel.LineWidth` gives the
code's length up, and a line wider than that is cut at it). The one evaluation is `ReportGroupPresentation.EvaluateCode` (GR3 — "at the start of the processing for each body
group, either during page advance processing … or whenever page advance processing is not performed"): from
`AdvancePage` at §2023:14.9.16.4 GR6c — after the page footing, which is therefore written with the OLD value — from
`PresentBody` for a body group that took no advance, and from the first GENERATE (whose report and page headings precede
its first body group). literal-1 may be a figurative constant (§2023:8.3.3.6.3 SR1): `CodeFigurativeCharacters` reads it as the string it denotes (ALL literal-1 is literal-1, ZERO, SPACE, QUOTE, HIGH-VALUE and LOW-VALUE one fill character; ALL symbolic-character-1 the one character SPECIAL-NAMES binds) and `Screen85CodeLiteral` asks §1985:XIII.3.6.3 SR1's two characters of that value. SR1/SR2/SR3 are COBOL2713 (`ResolveReportCode`, `ScreenReportCodeAgreement`); the clause is not
edition-gated, because the 2023 text does not say which edition introduced the identifier form and an unverified gate
would reject legal source (docs/CONFORMANCE.md A.4.11).

**SEVERAL REPORTS ON ONE FILE are LIVE (§2023:13.18.46).** An FD's `REPORTS ARE r1 r2 …` gives each report
its OWN `CobolReport` engine over the one file connector: each keeps its own LINE-COUNTER, page model, held-back lines and
physical position, so its records are its own pages whatever another report prints between them. A report that is about to
print claims the device (`CobolFile.ClaimPrintDevice`), at which the connector asks the other reports for the lines no later
line of theirs can change (`IPrintLineHolder.Yield`), so the records reach the medium
in GENERATE order and the codes of §2023:13.18.12 separate the reports' records; a line that a LINE PLUS 0 can still
overwrite stays held (§2023:13.18.35.4 GR3), and the close of the file drains every holder (`IPrintLineHolder.Drain`). `CLOSE` asks every associated report whether it is
still active (§2023:14.9.6.4 GR5, the `||` over the file's reports in `SequentialIoEmitter`). The REPORT clause's three
correspondence rules — a name with no RD (§2023:13.18.46.3 SR1), a name in two REPORT clauses (SR2) and an RD named by no clause
(§2023:13.14.3 SR1) — are COBOL2714 (`ScreenReportClauseNames`, the file resolution in `ResolveReports`).

**Every report clause operand is a per-evaluation window.** The PRESENT WHEN conditions, the SOURCE
and SUM operands, the VARYING FROM/BY expressions and the CODE identifier bind before the first statement and outside
every statement (`ReportWriterBinder.BindReportGroupClauses`), so the operand-evaluation steps they register (a function
activation, a §2023:15.4 subscript temporary store) are drained into each operand: a condition as `BoundPerEvaluation` (its own
IIFE in the presence probe), a SUM addend or VARYING expression as `BoundPerEvaluationExpr`, a SOURCE operand and the CODE
place beside the value (`ReportFieldSource.Steps`, `ReportCodeModel.Steps`). The emitter runs them at each evaluation
(`ReportClauseEmitter.Steps`): before the placement in the compose, inside the sum-addition closure, before each
VARYING setting (a BY with steps is stepped, never the closed form), inside the CODE read. A GENERATE or TERMINATE that can
reach a report with steps is the statement they were evaluated in (`ReportWriterBinder.Presenting` →
`BoundActivationSite`), never the FIRST procedure statement, so a function in a SOURCE operand or subscript runs at
each presentation and a FUNCTION in PRESENT WHEN is legal.

**A SUM written without FUNCTION in a report entry** is the SUM clause where a clause can begin, so
`SUM (A * B)` is the clause with a parenthesised addend, and the keyword-omitted SUM intrinsic where
the entry still owes an operand (`SOURCE WA + SUM(WB WC)`, `SUM OF SUM(WB WC)`): legal at COBOL 2002
when the REPOSITORY declares it (§2002:12.2.7.3 GR13), refused from 2014 by §2023:13.18.54.3 SR9 (COBOL7933,
`IntrinsicBinder.ReportSumClauseWord`). The lexer draws the line (DESIGN-frontend-grammar §1.9, `IsReportSumClauseKeyword`),
and the parse moves it where the clause reading cannot parse: after a complete addend, `SUM WA SUM (WB WC)` is the
function at COBOL 2002 (`ReportSumReading`; COBOL7933 from 2014), and where both readings parse the clause reading stands
(D-REPORT-SUM-KEYWORD).

**A report group item's USAGE is DISPLAY or NATIONAL, and a group entry's clause is inherited**.
§2023:13.18.60.3 SR7 — "Only the DISPLAY or NATIONAL phrase may be specified in any USAGE
clause associated with a report group item" — is ONE screen, `ReportEntryScreens.ScreenReportUsage`, asked
at the two points a usage becomes known: of the USAGE CLAUSE as it is captured (the rule's own subject, and
the only place a GROUP entry's clause is visible) and of the usage a printable item settles on when no
clause stated one (§2023:13.18.60.4 GR7/GR8's implied usage). The entry scope stack carries the effective usage,
which is GR1's "applies only to each elementary item in the group"; SR2's "the same usage shall be
specified in both entries" rides the same code (COBOL2198). **PAGE-COUNTER is a receiving operand**
wherever §2023:8.4.3.15.3 SR1 admits an integer data item — `Model.ReportPageCounterPlace` resolved at the one
receiving chokepoint, never a per-verb arm — and SR3's LINE-COUNTER prohibition is
COBOL2197 beside it.

**The REPORT SECTION entry grammar and the PAGE clause are the printed ones**:
`reportDescriptionEntry` is `RD … { constantEntry | reportGroupEntry } …` (§2023:13.8.2; the constant entry rides the
data description entry's own `constantEntryBody` and `ConstantEntryBinder.BindConstantEntry`, reached in source order by
`BindReportSectionEntries` and bound earlier on demand when a reference needs it. A constant is a
level-01 entry and so ends the report group before it: `ReportEntryRuns` is the one place the RD's entries are cut into
runs at their constant entries, and both `BindReportSectionEntries` and every flat screen (`ScreenReportLevelNumbers`,
`ScreenReportLineNesting`, `ScreenReportLineClauses`, `ScreenReportColumnClauses`, `ScreenReportEntryClausePresence`,
`ScreenReportVaryingClauses`) run per run, so no screen reads a hierarchy across a constant.
**§2023:8.5.1.3.2's equal-sibling rule** ("numerically equal level-numbers" for every item immediately subordinate to one
group; §2023:13.18.33.1 gives report group entries the data hierarchy) is `ScreenReportLevelNumbers`, once per written
entry, asking the data arm's own `ScreenImmediateMemberLevel` — COBOL2771, the code `BindEntries` reports for a
record. A constant's
`LENGTH OF` / `BYTE-LENGTH OF` may name a report entry: `DeclareReportEntries` records every named entry before
binding, `ReportLengthOperand` refuses a report group (§2023:13.10.3 SR11 — elementary report items only)
and measures an elementary one by its DESCRIPTION — PICTURE, USAGE (its own or the one an enclosing entry writes,
§2023:13.18.60.4 GR1), SIGN, JUSTIFIED, BLANK WHEN ZERO and the VALUE literals, decoded once per entry from the written
entries by `DescribeReportItem` and analyzed by `ReportPrintablePicture`, the two functions the report walk builds the
printable item from (`DataBinder.ReportItemDescription.cs`) — so the item measures the same wherever
the constant is evaluated: in the FILE SECTION, in an earlier group, earlier in its own group, or in the OCCURS
clause of an entry it is subordinate to; and `ScreenReportDescriptionHasGroup` reports an RD with no group entry, COBOL2708,
§2023:13.8.4); the report group entry's name slot is the data description entry's `dataName` (FILLER included,
§2023:13.18.20.3 SR3), read through `CstExtensions.NameOrNull`; and `reportPageClause` carries the page-width operand
(`integer-2 {COLS | COLUMNS}`, `ReportModel.PageWidth`, default 999 by §2023:13.18.39.4 GR5 → `CobolReport`'s page
width, the one the `Place` truncation and EC-REPORT-PAGE-WIDTH measure; §2023:13.18.14.3 SR6 screens each written COLUMN
operand against it, COBOL2710). The default is `DialectBehavior.ReportPageWidth`'s: at `--std 85` a report has NO page
width (`ReportModel.PageWidth` null, `CobolReport.NoPageWidth` at run time), since the 1985 PAGE clause prints no width
phrase (§1985:XIII.3.8.2) and its COLUMN NUMBER clause bounds no column, so SR6 and SR8 b)/c) do not arise there and only the
report file's record cuts a line (VCR row 7.90), `LAST {CONTROL HEADING | CH} IS integer-5` (`ReportModel.LastControlHeading`,
the control headings' lower limit, GR8 d)) and the `FIRST DE`/`LAST DE` synonyms; §2023:13.18.39.3 SR3 (a phrase
without integer-1) is COBOL2709. The TYPE clause's control rows are `{CONTROL HEADING | CH} (reportControlName
(OR PAGE)?)?` and `{CONTROL FOOTING | CF} reportControlName?` (`reportControlName : (ON | FOR)? (FINAL | dataReference)`,
§2023:13.18.57.2): `ReportGroupModel.OrPage` → the engine's `ReportGroup.OrPage`, and `ReportGroupPresentation.AdvancePage(causing)` ends
with `PresentOrPageHeadings` (§2023:13.18.57.4 GR6c: every OR PAGE heading, major → minor, as the first body group of the
new page via `PresentBody(reprint: true)` — no page-fit test; its NEXT GROUP clause, USE procedure, sum additions and SUM
reset take place as at its every other printing (§2023:13.18.37.4 GR2, §2023:13.18.54.4 GR2, docs/conformance/3/D-RW-OR-PAGE-REPEATED-HEADING.md, which
also decides where the group goes when that clause leaves it no room, `_reprintedHeadingEnd`); the page advance of a control
heading reprints only the headings above it, and that of a control footing at level j the headings at level j and
above, not those below it: the proviso's "lower control level" is the HEADING's level, the reading GR7 d) 4. and
IBM's Report Writer agree on). The GR7 d) upper limits are modelled as limits
(`ReportPageGeometry.GroupLimits`, the §2023:13.18.35.3 SR6c screen): a control heading below an OR PAGE heading, a detail and a
control footing sit after the last line of that heading, which `HeadingReach` walks from the last line of the nearest
OR PAGE heading above it instead of from FIRST DETAIL. **The COLUMN LEFT/CENTER/RIGHT alignment
phrase (§2023:13.18.14 F1)** is `reportColumnAlignment : LEFT | CENTER | RIGHT`, written optional in
`reportColumnClause` although the printed diagram shows a brace, because SR9 licenses its omission ("LEFT is
assumed") — with CENTER a context-sensitive token (§2023:8.10; cobol-words.json). **The keyword prefixes of the LINE,
COLUMN and SOURCE clauses are the CLOSED sets the formats print, never the cross product of their words:** `reportLineClause` opens `(LINE (NUMBERS ARE? | ARE | NUMBER? IS?) | LINES ARE?)` — §2023:13.18.35.2's brace
{LINE NUMBER IS | LINE NUMBERS ARE | LINES ARE}; `reportColumnClause` opens with a PLURAL half
`((COLUMN | COL) NUMBERS | COLUMNS | COLS) reportColumnAlignment? ARE?` and a SINGULAR half
`(COLUMN | COL) NUMBER? reportColumnAlignment? IS?` — §2023:13.18.14.2's six-way spelling brace with §2023:13.18.14.3 SR4 (ARE
only after COLUMNS, COLS or NUMBERS) and SR5 (IS never after them) splitting the [IS | ARE] bracket across the
alignment word; `reportSourceClause` opens `(SOURCE IS? | SOURCES ARE?)` — §2023:13.18.53.2's brace. The parser refuses the
complement (COBOL0001), so no bind screen is needed; `ReportClauseKeywordPrefixTests` enumerates every word
combination of the three clauses against the printed sets. A NUMBERS the format does not permit at its position is a
user-defined word by §2023:8.10 (`COLS NUMBERS 5` is a two-operand clause naming a constant NUMBERS). The word rides
`ReportColumnSpec.Alignment`, and ONE function, `ReportColumnSpec.AbsoluteLeftmost(printable-size)` (GR6 b)–d)), feeds both
the emitter's placement and GR9's horizontal counter (`AbsoluteRightmost`) AND the bind-time line-width walk; SR9's
absolute-only rule is COBOL2711, and an aligned item whose leftmost column falls before column 1 — a case the
standard states no outcome for — is COBOL2712 (CONFORMANCE §3). The phrase gates with the other 2002 COLUMN forms
(`report-multi-column-2002`).
**The ARRANGEMENT rules** have three homes, one per kind of fact:
- *Written clause* — `ScreenReportColumnClauses` (COBOL2745, once per written clause over the flat entry array):
  §2023:13.18.14.3 SR10a (a multiple COLUMN clause and an OCCURS clause in one entry — the COLUMN arm of the two-arm rule
  whose LINE arm is `MultipleLineOperands`) and SR10 b) (integer-1 occurrences strictly increasing); no PRESENT WHEN
  excuse. `ScreenReportPageIntegers` (COBOL2744, in `BindReportDescriptionClauses`, over the WRITTEN integers
  before the GR3 defaults): §2023:13.18.39.3 SR5 (page limit ≤ 9999) and SR6 (HEADING ≤ FIRST DETAIL ≤ LAST CONTROL HEADING
  ≤ LAST DETAIL ≤ FOOTING ≤ page limit, pairwise over the ones written).
- *One printable line* — `ScreenReportColumnArrangement` (COBOL2745), per `ReportLineModel` after the whole source
  element is described (the printable-size is a picture's), over `NominalPlacements` — THE one nominal horizontal walk,
  shared with the line-width computation: SR7 (absolute items by written column number, in order), SR8 a) (overlap),
  SR8 b) (an absolute item's rightmost column past the page width) and SR8 c) (an item of the relative tail past the page
  width); the last two only where the report has a page width (none at `--std 85`). Where a relative item stands depends on
  which of the items before it are present, so an overlap is refused when it is there in EVERY combination that holds the pair
  (`ReportPresence.InEvery`), and a tail is judged one alternative at a time (`ReportPresence.EachAlternative`); the line screen and
  the column screen ask the same two. The
  line's width is `ReportPageGeometry.FurthestColumn`, the furthest column any combination can reach. SR7 and SR8 a) hold for
  items "each subject to a different PRESENT WHEN clause": `DifferentPresentWhen` — each carries a clause (its own or an
  ancestor entry's below the line entry, or a GROUP INDICATE) the other does not.
- *ONE MODEL OF THE POSITIONS* — the rules speak of the items a description DEFINES, in the order it defines them: an OCCURS
  clause "causes the entry to define integer-2 distinct report items" (§2023:13.18.38.4 GR10), a multiple LINE clause is
  such an OCCURS clause (§2023:13.18.35.4 GR9) and each COLUMN operand is an item. So the line screen and the column screen walk
  the PLACED lines and items, every repetition and every operand of them, never the written entries: `LINE 3 OCCURS 3 STEP 2` then
  `LINE 6` is out of order (3 5 7 6). `ReportPageGeometry.RepetitionsApart` says whose a pair is: two consecutive
  repetitions of a repeating entry that states a STEP are SR26's (COBOL2021) when they share a line or a column, and every other pair,
  absolute lines and columns that interleave included, is §2023:13.18.35.3 SR6's or §2023:13.18.14.3 SR7/SR8's. Different PRESENT
  WHEN clauses excuse a pair from any of them (§2023:13.18.41.4 GR3). The line screen compares the order over the occurrences that
  decide it, the first two and the last (`InDecidingOccurrence`), and finds the lines that share a number by the number, over all
  of them, so a long repetition costs little more than a short one.
- *One report group* — `ScreenReportGroupLines` (COBOL2199), per group once it is complete: §2023:13.18.35.3 SR6a (absolute
  lines in increasing order), b) (equal absolute lines overlap; a relative line of integer-2 zero is excepted by
  §2023:13.18.35.4 GR3), c) (every absolute line within `GroupLimits`, the §2023:13.18.57.4 GR7/GR8 limits) and e) (an absolute
  line described after a relative one), each excused only by different PRESENT WHEN clauses on the lines'
  chains (`ReportLineModel.Entry`, `PresentWhenClauses`); d) (an unconditional absolute line, then relative lines carrying
  the last line past the lower limit, `ReportPresence.EachAlternative`) through
  `LinePlacements`, the one placement walk, asked for a chosen set of present lines. `GroupLimits` takes the WIDEST region each conditional limit allows (docs/CONFORMANCE.md, the
  report group limits determination), so the screen never refuses a line some presentation may place there. The
  RELATIVE halves of §2023:13.18.39.4 GR1/GR2 are the same function's: a report or page heading, page footing or report
  footing of relative lines is refused when `MinimumLastLine` carries its last line past its lower limit (the page
  limit for the footings, GR2 a)) and when its candidate FIRST line — `MinimumLastLine` asked for that line alone,
  every line above it absent — falls above `RelativeFirstLineFloor` (HEADING for the headings, FOOTING + 1 for the
  footings, GR2 c)/g)); a report footing whose first line is the bare `ON NEXT PAGE` starts at HEADING (GR7 f). ⚖ At
  `--std 85` the description fixes the group a page heading or report footing follows (1985 has no PRESENT WHEN: the
  report heading precedes the page heading on page 1, the page footing precedes the report footing), so the walk of
  a heading or footing of relative lines starts from that group's final LINE-COUNTER (`Cobol85FinalLineCounter`, through
  `ReportLinePlacement.AfterHeadingOrFootingNextGroup`; §1985:XIII.3.10.10 GR3b, §1985:XIII.3.16.4 GR4):
  a report footing carried past the page limit is refused on §1985:XIII.3.15.3 SR1 with §1985:XIII.3.10.10 GR2, and a
  page heading carried onto FIRST DETAIL on §1985:XIII.3.8.4 GR1c, both COBOL2199. From COBOL-2002 the preceding group is
  conditional and an over-long group is a run-time EC-REPORT-PAGE-LIMIT matter (§2023:13.18.35.4 GR2), so the walk
  starts from the region as before.
- *The set of groups* — `ScreenReportGroupCensus` (COBOL2749), once every CH/CF has its control level:
  §2023:13.18.57.3 SR13 (RH/PH/PF/RF at most once), SR14 (one CH and one CF per control level, counted per RESOLVED level so
  an omitted operand and a written one collide) and SR15 (at least one body group). The run-time `AddGroup` holds one
  slot per type and level, so an unscreened duplicate replaced the first group silently.
The run-time conditions the screens cannot decide stay EC-REPORT-COLUMN-OVERLAP/-LINE-OVERLAP/-PAGE-WIDTH/-PAGE-LIMIT
(default-off). EC-REPORT-* checking is default-off
(SSOT §18.16). The engine raises, each bound PRECISELY to GENERATE and TERMINATE (`EcBinder`'s report-production
names) and each resuming where §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 put it — "at the next report item, line, or report
group, whichever follows in logical order":
- EC-REPORT-SUM-SIZE (§2023:13.18.54.4 GR3/GR4, fatal);
- EC-REPORT-LINE-OVERLAP (§2023:13.18.35.4 GR3 — `PresentLine`, a line number the page already holds; the overlapping LINE is abandoned);
- EC-REPORT-PAGE-LIMIT (§2023:13.18.35.4 GR2 — `PresentLine`, a line of a paged report below the lower limit of its group,
  `LowerLimit`: LAST CONTROL HEADING, LAST DETAIL and FOOTING for the body groups, else the page limit; the rest
  of the GROUP is abandoned, its NEXT GROUP and end-of-group reset with it);
- EC-REPORT-COLUMN-OVERLAP (§2023:13.18.14.4 GR4 — `CobolReport.Place` over the `ReportLineImage` occupancy; the
  overlapping ITEM is not placed);
- EC-REPORT-PAGE-WIDTH (§2023:13.18.14.4 GR5 — `Place`; the line is truncated at the page width and printed, the
  outcome GR5 states, raised or not; the page width is the PAGE clause's integer-2 COLUMNS operand, else
  §2023:13.18.39.4 GR5's default 999 — `ReportModel.PageWidth` → the `CobolReport` constructor).
- EC-REPORT-VARYING (§2023:13.18.64.4 GR5, fatal — `CobolReport.VaryingInteger`, called by the compose of the line
  carrying the counter; a declarative with RESUME AT NEXT STATEMENT continues after the unsuccessful statement,
  and with checking off the counter takes the value's integer part).

## 6. Design authority (this doc + the cited GRs, not the legacy)

The implementation follows THIS doc + the cited GRs rather than a §-by-§ port of the legacy (whose
report-file content is wrong — §7). The SSOT (§15.5 and its §14 verb table) records RW's locked scope and its §0.5
deep-dive table points here.

## 7. Hazards & oracle holes (validated)

1. **The legacy report-file content is NOT a content reference.** Two proven bugs: RW102A's
   `PIC 9(3) SOURCE IS WS-COUNTER` (a `PIC 9(6)` holding 1) printed `000` — a raw left-justified byte copy
   truncated to 3 — where §2023:13.18.53.4 GR1's implicit MOVE yields `001`; and `SOURCE IS LINE-COUNTER` printed
   blank. Only the CCVS print file is golden-compared; the conformance net checks the spec content.
2. **Registration order** (§4): report FDs must register with the connectors, before any engine write.
3. **GR6 ordering**: `PresentLine` is the single method that sets LINE-COUNTER before composing — do not
   per-group reorder.
4. **First-GENERATE exemption** (§2023:13.18.35.4 GR4): no page-fit for the chronologically first body group —
   RW101A's first detail lands at line 1, never triggers an advance.
5. **Trial-sum reading** (§2): Σ over ALL relative lines; the other reading shifts every page boundary.
6. **`\f` and the print stream**: a page advance appends a form feed to the stream after the page's last
   record, or after a record of the code alone when the device does not stand on that record (`PageAdvance.Feed`); read-back style tests must keep markers clear of it (`String.ReplaceLineEndings` treats FF as a
   line ending).

## 8. Verification

- NIST: RW101A, RW102A, RW103A, RW104A GREEN (byte-match, `--std 85 --nist`) — counters (INITIATE values,
  per-GENERATE LINE-COUNTER, page-advance PAGE-COUNTER/FIRST-DETAIL placement over 3-page runs).
- `tests/WiseOwl.Cobol.Tests.Conformance/ReportWriterConformanceTests.cs` (15 spec-derived tests): INITIATE GR1;
  GR5b3 first-body placement; GR4c trial-sum overflow; the §2023:13.18.53.4 GR1 content checks (the two legacy
  bugs); PH composes its own line (GR6); RH-once/PH-per-page (GR4a/GR6f); PF at advance + final-page PF→RF
  (GR6a/GR6f/GR3c); TERMINATE-without-GENERATE (GR2); control-break prior/new values (GR4a); SUM
  accumulate/reset/UPON (GR2/GR7); USE BEFORE REPORTING (GR8); LINE-COUNTER receiving rejection (SR3);
  the §2023:13.18.41.4 GR3g absent-SUM neither-prints-nor-resets case.
- **⛔ EVERY corpus golden and unit fact below that observes report CONTENT lives at `--std 2023`, and the reason
  is not the Report Writer** (an 85 subsystem): the only way to read a report file back is a second SELECT with
  `ORGANIZATION LINE SEQUENTIAL`, a COBOL-2023 introduction (§2023:12.4.5.10.3 GR2), and a WiseOwl COBOL
  report file is host-newline-delimited text (CR LF on Windows, LF on Linux and macOS: DOC-A.1-159) whatever its own ORGANIZATION, so a record-sequential read-back of it is
  misaligned. `ReportWriterConformanceTests` compiles whole at 2023 for that reason, and the nine 2002 goldens
  moved to `tests/conformance/2023/`. `pb326_flow_report_unconditional` dropped its read-back instead (COBOL-85 refuses the program,
  §1985:XIII.4.9.3 SR3, so it is accepted from 2002):
  §2023:14.9.49.4 GR8/GR9d run the USE BEFORE REPORTING declarative once per PRESENTATION, so its `WS-N` already
  counts the detail lines the read-back was re-counting.
- Corpus goldens for the four statement-precondition conditions, all byte-exact and verified by
  RUNNING: `pb326_flow_report_unconditional` (the §2023:14.9.49.4 GR10 *unsuccessful / state unchanged* half with no
  `>>TURN` at all, accepted from 2002 — the nested GENERATE produces nothing); `conformance:cases/14.9.49-USE/pb326_ec_flow_report` (its
  checked twin — the F3 declarative sees EC-FLOW-REPORT and RESUMEs); `conformance:cases/14.9.49-USE/pb326_flow_report_cross_report` (the
  range is the RUN UNIT's — a GENERATE of a SECOND report from inside report R-A's declarative is refused, and
  the same GENERATE succeeds once MAIN has left the range); `conformance:cases/14.9.21-INITIATE/pb326_ec_report_file_mode` (two arms — not
  open, and the two modes §2023:14.9.21.4 GR3 permits; an INPUT or I-O open of a report file is not writable source,
  §2023:14.9.27.3 SR1 → COBOL2371 — with the follow-on EC-REPORT-INACTIVE proving that
  GR3's "no action is taken" left the report inactive); `conformance:cases/14.9.16-GENERATE/pb326_ec_report_active_inactive` (GR2's "no other
  effect" witnessed by a SUM counter that keeps its total across a refused second INITIATE).
- Corpus golden `conformance-suite/cases/13.18.14-COLUMN/rw_present_when.cob` (+`.out`, byte-exact, verified by RUNNING): the
  PRESENT WHEN line collapse across a present and an absent presentation (the relative TAIL line re-anchors on
  LINE-COUNTER, §2023:13.18.41.4 GR2b), field-level suppression within a present line, and `COLUMNS ARE 12 16 20 …
  VARYING RV-IDX FROM WS-SEQ BY 2` with the counter as SOURCE (per-presentation FROM). Negatives:
  `present-when-at-85` (0900), `report-varying-no-repetition` (1559 §2023:13.18.64.3 SR1),
  `present-when-group-indicate` (1559 §2023:13.15.3 SR17). Matrix rows `report-present-when-2002` /
  `report-varying-2002` / `report-multi-column-2002` ACTIVE (+ `report-multi-line-2002` pending).
