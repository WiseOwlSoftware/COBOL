## Entry 4211 — 2026-11-30 22:22 PST — A numeric literal is split once; a refused exponent no longer crashes the binder; the VALUE-literal screen and the TYPE and SAME AS composition leave DataBinder; the CLDR builder splits along its concerns

Wave 20262228 group B (kb/Work PB1754's fix lane) landed six of its eleven notes: PB6467, PB6459, PB6430, PB6449,
PB6469 and PB6424, and returned SPLIT. Wave 20262237 group A replayed its eight commits onto main d6fd139405 (a clean
cherry-pick) and extracted the VALUE-literal screen (PB6464) and the TYPE and SAME AS composition (PB6468's second
cluster) out of `DataBinder.cs`; PB6466, PB3252 and PB3289 stay open (below).

**PB6467 (defect).** Re-probed on the base: `01 X PIC 9(5) VALUE 1.5E99999999999.`, the same VALUE on a
`PIC +9.99E+99` and on a level-88 were each `internal compiler error ... OverflowException` (exit 70) after COBOL1661 had
refused the literal under §2023:8.3.3.3.3 SR3: `NumericLiteral.ExpandFloatingPoint` and `DataBinder.ValidateNumericValue`
parsed the exponent with `int.Parse`. The fix reads the exponent through one bounded reader
(`NumericLiteralParts.TryExponent`); `NumericLiteral.TryExpandFloatingPoint` declines an exponent past
`NumericLiteral.WidestExponent` (9999), so a ten-digit exponent that fits an int no longer asks for two thousand million
zeros, and `ValidateNumericValue` asks nothing more of such a literal. After: COBOL1661 alone, exit 65. Golden
`8.3.3.3.3-Floating-point-numeric-literals/pb6467-floating-literal-exponent-past-int`, refused at 2002, 2014 and 2023.
Inventory batch (`record_verdicts`, 3 records, GAP 0 → 0): GR-8.3.3.3.3-5 retires `#ExpandFloatingPoint` for
`#TryExpandFloatingPoint` and `#TryParse`; SR-8.3.3.3.3-3 gains the golden; SR-13.18.63.3-3's prose names the new member.

**PB6459 (unify).** `NumericLiteral.TryParse` is the one split of a literal's text into `NumericLiteralParts`; the seven
`NumericLiteral` readers and six more hand splitters the sibling sweep found (`DataBinder.MagnitudeOfNumericLiteral`,
`DataBinder.IsNumericLiteralForm`, `DataBinder.ValidateNumericValue`, `AlgebraicRange.ParseMagnitude`, the §2023:14.7.7
composite's literal shape, `SendersSignStore`'s sign and digit readers) read it. `CobolNum.GroupDigits` stays: the
runtime reaches no Frontend type and reads either separator.

**PB6430.** `CollationKeyCache.DefaultConfig` uses the `field` keyword; `CldrTailoringBuilder.Line` a primary
constructor; `RunUnitStateDriftTests` names the backing field.

**PB6449.** `DataBinder.LeavesOf` is `DataItem.LeavesOf` (an explicit-stack walk); `binder-member-readers.json` drops it.

**PB6469.** `DataBinder.CompositionClause` holds the codes and rules TYPE and SAME AS report their shared restrictions
under, and one screen per restriction (superordinate USAGE/SIGN/GROUP-USAGE, level 77, file-section object reference,
EXTERNAL type, STRONG placement, the copy's BASED screen) serves both expansions, each keeping its order and its
continue-or-abandon. Codes unchanged; three SAME AS messages take the shared sentence.

**PB6424.** `CldrImportExpander` and `CldrReorderPlanner` leave `Builder.Run`; the weight lines and the built-so-far
overlay are their own files of the partial class; `SpecialPosition` stays in `Builder` (decision in the note).

**Self-review.** Architecture: each extracted type has one job; the composition screens stay on DataBinder until
PB6468 moves the expansion. Full code: every replaced splitter was compared arm by arm (sign, leading zeros, scale,
exponent, failure on non-numeric text); the two places a result differs are an exponent digit no longer read as a
significand digit and a refused literal no longer expanded. Performance: the parse allocates one digit string per call,
as the replaced `Remove`/`Replace` calls did. Duplication: no splitter of a canonical numeric literal is left in the compiler.

**Targeted tests.** Unit: 588/588, 312/312, 153/153, 430/430, 89/89 passed. Conformance: 280/280 (floating literals,
the pb6467 refusal at 2002, 2014, 2023), 417/417 (TYPE, TYPEDEF, SAME AS, EXTERNAL), 187/187 (arithmetic composite, MOVE)
and 300/300 (the arithmetic statements: the composite's literal shape now throws on a bound literal that does not
split, where it used to count whatever characters it met) passed. `code_read_landing.py`: no stored code read names code this change moves.

**Wave 20262237 A: the replay.** The eight commits of `worktree-wf_3a809b99-013-2` cherry-picked onto main d6fd139405
without a conflict; the build is 0/0. RepoDrift then found two things the first branch could not see:
`StandardDesignationDriftTests` refused the three composition messages that typed `ISO ` before a citation held in
`CompositionClause` (now `EditionInfo.Designated`), and `TwoArmCiteRatchetDriftTests` only appeared to fall while the new
files were untracked (it reads the tracked tree; staged, the count is the baseline's).

**PB6464 (extract).** `Binding/ValueLiteralScreen.cs`, reached as `DataBinder.ValueLiterals`, is the §2023:13.18.63.3
VALUE-literal screen over the `EditionContext` alone: `ScreenValueLiteral`, `ValidateValueCategory`, `ValidateNumericValue`,
`ScreenNumericEditedNumericLiteral`, `ScreenRangeLiterals`, `ScreenTableValueLiterals`, `ScreenPictureDigitCapacity` and the
static `StoredShapeOf`, moved text unchanged. The entry walk, the condition-name binder, `ReportSectionBinder`, the two VALUE
passes and `StatementValidation` call it. `ConditionValueOf` (a §2023:14.7.8 ordering under the collating sequence) and the
parse-tree readers stay. 24 inventory rows re-sited; the four stored 1985 code reads naming moved members re-read
(slice `1985-c10-pb6464`: every stored probe re-run at `--std 85` printed what the read recorded; 4 confirmed).

**PB6468 (extract).** `Binding/TypeExpansion.cs` (`DataBinder.Expansion`) holds the TYPE and SAME AS composition and
`Binding/UserWordDeclarations.cs` (`DataBinder.Words`) the §2023:8.3.2.2 declaration funnel; both take the binder as
`LinkageBinder` does. The moves were mechanical: the bodies moved unchanged, the compiler named every binder member they
read, and each became `data.X` (seven binder members widened to internal, each listed in `binder-member-readers.json` with
its one new reader). 36 `DeclareUserWord` call sites in 17 files call `Words.DeclareUserWord`. The drift tests that pinned a
member to `DataBinder.cs` follow it (description-copy completeness, the registration funnels, the reference-identification
closed list, the census funnels, the inline-edition ratchet). 86 inventory rows re-sited in all; one 1985 code read
re-read (slice `1985-c11-pb6468`). The `BindEntry` split is PB6466's.

**Neutrality.** `compare_oracle.py` against main d6fd139405 over 24043 cases: the only differences are the three
`pb6467` refusal cases this branch adds and `g2-same-as-77-group@2002`, whose COBOL1555 message PB6469 reworded.

**Not done.** PB6466 (`BindEntry`, 900 lines over some 50 locals, into a clause record, per-clause screens and a build
step), PB3252 (C# text in the bound model: about 200 sites) and PB3289 (the imageless-group verdict moved from 14 emit-time
guards to the binder) are each a restructuring wave of their own.

**The audits' find.** `gate.py --audits-only` was RED on CITATIONS: the VALUE screen's floating-literal range message
carried the unread designator `§2023:8.3.3.3.3 r3`, listed in the cite-resolve baseline at its old `DataBinder.cs` line, and
the baseline may only shrink. The citation is §2023:8.3.3.3.3 SR3 (the exponent's range "is implementor-defined"), repaired
at the three sites that wrote it (ValueLiteralScreen, ExpressionBinder, CompileTimeExpressionEvaluator); the baseline is
1857 → 1854. Then `=== GATE AUDITS: GREEN` (37 audits). Targeted verdicts: Unit 43647/43647, RepoDrift 270/270,
Conformance drift and VALUE/TYPE/SAME AS/user-word tests 1091 (3 anchors repointed, then 37/37), the pb99 and floating-literal
cases 74/74, the pb6467 refusal Passed at 2002, 2014 and 2023; `semgrep/verify.py` PASS; `generate.py --check` GREEN.

