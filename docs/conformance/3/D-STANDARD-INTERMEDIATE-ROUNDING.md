- **D-STANDARD-INTERMEDIATE-ROUNDING — the INTERMEDIATE ROUNDING phrase that standard arithmetic implies when none is
  written, and the mode in which TRUNCATION rounds a value to 31 digits (§2014:8.8.1.3.1.3.1, §2014:8.8.1.3.1.3.4,
  §2014:11.9.9.2 GR2)**: **INTERMEDIATE ROUNDING IS TRUNCATION is implied, and under it, written or implied, the rounding to 31
  digits is to the nearest value, half away from zero, whatever the DEFAULT ROUNDED clause says.** Only COBOL-2014 has the
  question: COBOL-2002 has no such clause, and COBOL-2023 has no ARITHMETIC IS STANDARD. For standard-decimal arithmetic the
  text names the implied phrase itself, NEAREST-AWAY-FROM-ZERO (§2014:11.9.9.2 GR4a).

  **The phrase.** For standard arithmetic §2014:11.9.9.2 GR2 sends the reader to §2014:8.8.1.3.1.3, whose rules say "specified or
  implied" of NEAREST-AWAY-FROM-ZERO and of TRUNCATION and name neither as the implied one. The informative annex names it:
  "If the INTERMEDIATE ROUNDING clause is not specified, INTERMEDIATE ROUNDING IS TRUNCATION is implied" (§2014:D.16.1).

  **The mode.** The 2014 text does not name it. Under TRUNCATION a value that is compared, passed as an argument, or moved without
  the ROUNDED phrase is rounded to 31 digits "as described for the ROUNDED phrase" (§2014:8.8.1.3.1.3.4), where the rules for the
  other phrases name a clause of that phrase. **The mode is carried over from the 2002 text**: the sentence and its three
  situations are those of §2002:8.8.1.3.1.3, where the ROUNDED phrase has one rounding, half away from zero (§2002:14.6.3), and "The
  implicit intermediate rounding specified in this International Standard is unchanged from previous editions" (§2014:D.16.1). A note
  to the list of processor-dependent elements agrees: nearest-away-from-zero intermediate rounding is required under standard
  arithmetic "in order to provide the default behavior for intermediate rounding" (§2014:A.3, item 5, NOTE 1). That note also
  makes the choice of the implied phrase one without a consequence: both candidates round alike.

  **The readings not taken.** (1) The DEFAULT ROUNDED clause gives the mode, because a ROUNDED phrase without MODE is rounded as
  that clause says (§2014:14.7.3.2 GR1). But the clause "specifies the type of rounding that applies to any explicit ROUNDED phrase
  that does not include an explicit MODE phrase" (§2014:11.9.5.2 GR1), and the three situations have no such phrase: the third is
  defined by its absence. (2) The value is truncated, because without the phrase "execution is as if ROUNDED MODE IS TRUNCATION had
  been specified" (§2014:14.7.3.2 GR2). That is the rule of the resultant identifier, applied after the 31-digit rounding, and it
  would contradict both the 2002 result and the note.

  With DEFAULT ROUNDED MODE IS NEAREST-EVEN, IS TRUNCATION, IS PROHIBITED or no such clause, the 32-digit value 1000000000000000000000000000002.5 is moved
  and compared as 1000000000000000000000000000003; `COMPUTE R ROUNDED` of it takes the clause. <!-- maintainers: Implemented in
  `OptionsModel.IntermediateRounding` and `NumericRenderer.SidiRoundingOf`; pinned by
  `conformance:wiseowl/cases/8.8.1.3.1.3@2014-Standard-intermediate-data-item/pb9104_standard_implied_truncation` (implied) and
  `conformance:wiseowl/cases/8.8.1.3.1.3@2014-Standard-intermediate-data-item/pb7714_truncation_is_not_the_default_rounded_mode` (written). -->
