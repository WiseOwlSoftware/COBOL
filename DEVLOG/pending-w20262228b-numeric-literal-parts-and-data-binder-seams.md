## A numeric literal is split once; a refused exponent no longer crashes the binder; the VALUE-literal screen and the TYPE and SAME AS composition leave DataBinder; the CLDR builder splits along its concerns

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
