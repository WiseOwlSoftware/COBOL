## PB7021: OO diagnostics name a class, an interface and a method as written

**The mechanism.** PB6176 gave data items, files and procedure-names a written spelling beside the comparison key, so a
diagnostic at `--std 2002` no longer prints the private-use stand-in the lexer holds for a letter 2002's Annex D does not
fold (U+10A0, §2002:8.1.2.1 GR4c). Its sweep left one OO message, `OoConformance.ReturningCircularity`. The re-probe showed
the mechanism is wider: no OO symbol carried a written spelling, so every OO message that named a class, an interface or a
method printed the key.

**Re-probe (this build, `--std 2002`).** The circularity refusal (COBOL0841) printed `references 'I<U+E1D4>CIRC'`. The
implements arm (COBOL0841), the override arm (COBOL0829), INVOKE's USING-count refusal (COBOL0828) and its typed-receiver
refusal (COBOL0825), the duplicate-method refusal (COBOL0822) and the PROPERTY subject refusal (COBOL2563) printed the
stand-in too.

**The fix.** The OO symbols carry PB6176's shape: a `WrittenName` (`CobolWordRule.WrittenSpelling` of the CLASS-ID,
INTERFACE-ID or METHOD-ID word) and a derived `DisplayName` (`WrittenName ?? Name`). An accessor's `DisplayName` is the
roster name formed from the written property-name, and a PROPERTY clause's generated accessor takes its subject's written
data-name as its `WrittenName`, so `SourceName` prints `GET PROPERTY` with the written name. A symbol this group did not
write (BASE, an imported class) prints its name. `ReturningCircularity` compares table keys, so it prints through `ObjectClassNames.DisplayNameOf`. The
class, interface and method interpolations in `OoConformance`, `OoClassTableBuilder`, `OverrideResolver`, `OoDriver`,
`OoDataBinder` and `OoBinder` read the display names. The comparisons still read `Name`.

**Goldens.** `OoNameWrittenTextTests` covers the circularity arm, the implements, override and INVOKE arms, and the
duplicate-method and PROPERTY arms at 2002, 2014 and 2023. Each asserts the written text and that no stand-in reached a
diagnostic. The conformance case `wiseowl/cases/9.3.7.1.2@2002-Conformance-between-interfaces/pb7021-returning-circularity-names-as-written`
is refused at 2002, 2014 and 2023 and expects the written names.

**Rows.** None. This is a diagnostic-text defect, and the refusals were already correct.

**Not reached.** An object-reference description carries only its key (`ObjectRefDescriptor.Name`, the run time's
`ObjectReferenceOperand.Name`), and the SET table's refusals (COBOL0867) print it. Fixing that changes the run time's public
surface, so the report leaves it as a lead.
