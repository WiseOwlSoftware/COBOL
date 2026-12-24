- **D-STANDARD-INTERMEDIATE-ROUNDING — the INTERMEDIATE ROUNDING phrase that standard arithmetic implies when none is
  written (§2014:8.8.1.3.1.3.1, §2014:8.8.1.3.1.3.4, §2014:11.9.9.2 GR2)**: **INTERMEDIATE ROUNDING IS TRUNCATION.** Only
  COBOL-2014 has the question: COBOL-2002 has no such clause, and COBOL-2023 has no ARITHMETIC IS STANDARD. For
  standard-decimal arithmetic the text names the phrase itself, NEAREST-AWAY-FROM-ZERO (§2014:11.9.9.2 GR4a). For standard
  arithmetic GR2 sends the reader to §2014:8.8.1.3.1.3, whose rules speak of a phrase "specified or implied" and name none
  that is implied. Two parts of the text settle it. The informative annex says "If the INTERMEDIATE ROUNDING clause is not
  specified, INTERMEDIATE ROUNDING IS TRUNCATION is implied" and that standard arithmetic is "unchanged from previous editions"
  (§2014:D.16.1), and the rule for TRUNCATION, to 31 digits in the three situations, is the only rule COBOL-2002 had
  (§2002:8.8.1.3.1.3). So a program without the clause keeps its COBOL-2002 results.

  The consequence is the mode. Under TRUNCATION a value that is compared, moved without the ROUNDED phrase, or passed as an
  argument is rounded to 31 digits "as described for the ROUNDED phrase" (§2014:8.8.1.3.1.3.4), and that phrase without a mode
  takes the DEFAULT ROUNDED MODE clause (§2014:14.7.3.2 GR1). With DEFAULT ROUNDED MODE IS NEAREST-EVEN the 32-digit value
  1000000000000000000000000000002.5 is moved as 1000000000000000000000000000002; with no DEFAULT ROUNDED clause it is moved as
  1000000000000000000000000000003. Implemented in `OptionsModel.IntermediateRounding` and `NumericRenderer.SidiRoundingOf`; pinned by
  `conformance:wiseowl/cases/8.8.1.3.1.3@2014-Standard-intermediate-data-item/pb9104_standard_implied_truncation`.
