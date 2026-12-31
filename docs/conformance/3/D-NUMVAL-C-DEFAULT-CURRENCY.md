- **D-NUMVAL-C-DEFAULT-CURRENCY — without argument-2, NUMVAL-C takes the program's own currency string.** §2023:15.68.3 AR3
  (§2014:15.63.2 AR4, §2002:15.55.2 AR4) requires that there be one currency string, "either the default currency sign or a
  currency string specified in the SPECIAL-NAMES paragraph". The format that follows then lets the argument hold only the
  default currency sign. Wise Owl COBOL takes the one string of the program: `$` when the CURRENCY SIGN clause is absent, and
  the string of the clause when it is present. With `CURRENCY SIGN IS "EUR"`, `FUNCTION NUMVAL-C ("EUR 12.50")` is 12.50, and
  `"$ 12.50"` is not a valid argument, which TEST-NUMVAL-C reports. A program thus reads back the amounts it edits. A program
  with two currency strings has to write argument-2 (COBOL1644).
  <!--maintainers: Pinned by
  `conformance:wiseowl/cases/15.68.3-Argument-rules/numval_c_takes_the_string_of_the_currency_clause`. -->
