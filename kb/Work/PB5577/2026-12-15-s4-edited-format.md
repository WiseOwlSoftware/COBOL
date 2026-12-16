# PB5577: the edited-picture format check built (2026-12-15)

This file stands beside the note (CLAUDE.md rule 8) and records the edited-picture format check of S4. Each probe was compiled and run at
`--std 2002` and `--std 2023` with the branch's `cobol` (`conformance-suite/cases/14.9.50-VALIDATE/pb5577-validate-edited-format`,
`conformance-suite/wiseowl/cases/13.18.40-PICTURE/pb5577_validate_picture_locale`); the two editions agree on every row. "invalid" is
EC-VALIDATE-FORMAT raised.

| Rule | Picture | Content | Expected (spec) | Now |
|---|---|---|---|---|
| §2023:13.18.40.4 GR15 (Z, 9, `.`) | `ZZ9.99` | `" 12.34"` / `"  1.5 "` / `"1 2.34"` / `"  0.00"` | valid / invalid / invalid / valid | matches |
| GR15 (`-` sign) | `-ZZ9` | `"- 12"` / `"+ 12"` / `"  12"` | valid / invalid / valid | matches |
| GR15 (`/`) | `99/99/99` | `"12/31/99"` / `"12-31-99"` | valid / invalid | matches |
| GR15 (B, X) | `XXBXX` | `"AB CD"` / `"ABXCD"` | valid / invalid | matches |
| GR15 (A, `/`, 9) | `AA/99` | `"XY/12"` / `"X1/12"` / `"XY/1A"` | valid / invalid / invalid | matches |
| GR15 (E) | `+9.9E+99` | `"+1.5E+02"` / `"+1.5X+02"` | valid / invalid | matches |
| GR15 (CR, DB) | `999CR` | `"123CR"` / `"123  "` / `"123DB"` | valid / valid / invalid | matches |
| GR15 (floating cs) | `$$$9.99` | `"  $1.50"` / `"$  1.50"` | valid / invalid | matches |
| §2023:13.18.8.4 GR1 (BLANK WHEN ZERO) | `ZZ9 BLANK WHEN ZERO` / `9.99` | all spaces | valid / invalid | matches |
| GR15 (`*`) | `***9` | `"**12"` / `"*1*2"` | valid / invalid | matches |
| GR15 (N, B) | `NNBNN` | `N"AB CD"` / `N"AB/CD"` | valid / invalid | matches |
| §2023:13.18.18.4 GR3 with GR15 | `ZZ9 DEFAULT 7 DESTINATION OUT-E` | `"1 2"` | invalid; OUT-E receives the default, `"  7"` | matches |
| §2023:13.18.40.4 GR19 | `$9 LOCALE US SIZE 2` (en-US) | `"$1"` / `"1$"` / `"X1"` | valid / invalid / invalid | matches |

Before: every row was COBOL7363 ("the edited item ... has a format check this stage does not build").

**What was missing.** Stage one refused an operand holding an edited item, since a check that passed it would report a record the standard
calls invalid. GR15 says, symbol by symbol, what each position "will be checked to contain". For a numeric-edited picture a position-by-position
test is not enough, because a suppression, floating or sign position is right only where editing puts it. The test that answers it is the
one the de-editing MOVE already makes under EC-DATA-INCOMPATIBLE checking (§2023:14.6.13.2 GR4): de-edit, edit again, compare. The three
de-editors (`CobolEdit.DeEdit`, `CobolEdit.DeEditFloat`, `CobolLocaleEdit.DeEdit`) now run a core that reports the mismatch instead of
raising, and the VALIDATE predicates (`ConformsToPicture`, `FloatConformsToPicture`, the locale twin) call the same core, so the MOVE and
VALIDATE cannot disagree. Alphanumeric-edited and national-edited pictures have simple insertion only (§2023:13.18.40.5 GR2, Table 7), so
their test is positional (`CobolEdit.SimpleInsertionConforms`; 'A' uses the ALPHABETIC class test under the program's classification). The
binder binds `BoundPictureConformance` and the condition renderer picks the predicate by the picture.

**Riding along (the VARYING commit and #2820 missed them; RepoDrift and the VALIDATE conformance filter ran in full here).**
- PRESENT WHEN in a level-1 or level-77 entry was accepted once #2820 lifted the clause's decline: §2023:13.16.3 SR20 (§2002:13.14.2 SR18,
  §2014:13.16.2 SR20) is now COBOL9097 in `ValidateBinder.ScreenEntry`. The fixtures `l1-present-when-level-01`/`-77` expected the
  decline (COBOL1708) and now expect the rule; SR-13.16.3-20 keeps CONFORMS on the real check, and 2002-SR-13.14.2-18 goes from DIVERGES
  to CONFORMS. The `validation-clauses-2002` matrix row's source now writes VALIDATE-STATUS, the one clause still declined.
- `pb5577-validate-edited-operand-unbuilt` (the COBOL7363 refusal of an edited operand) is deleted: the check it pinned as missing is built.
- `ValidateCounter.Name` is classified as a COBOL word on the backend input (`BackendContract.Table`).
- `DeclareCounters` read the edition year inline; it now reads the edition gate's verdict for `validation-clauses-2002`
  (`ConstructRegistry.GateErrorCodeAt`), as the statement binder does.
- `VaryingCounterModel`, split out of the report model, is a new pair of the tolerated `Lowering.Verbs -> Compiler.Binding` row. It is
  the same report-model leak, removed by PB2420, so the pair is listed under PB2420 and `walkUses` is 43.
- `UnconvertedCSharpSites.json` lists seven more `ValidateEmitter` members. **Decision:** the VALIDATE emitter is an unconverted family.
  Every condition and number it writes comes from `ConditionRenderer` and `NumericRenderer`, which return text, so any member of it can
  build a node only through the hatch (`EmitBuilder.Text`), and that counts as raw text too. The members are the emitter's own code split
  by job (`Walk`, `Visit(ValidatePresent)` from #2820; the stage-five, counter and pinned-occurrence members from S4). Folding them back
  into the four listed members would build one long method only to keep a key. The precedent is `ReadEmitter.EmitRecordLanding`
  (1acf3b6882), an extraction that joined the list. The family's conversion belongs with the renderers' conversion under PB6838.
