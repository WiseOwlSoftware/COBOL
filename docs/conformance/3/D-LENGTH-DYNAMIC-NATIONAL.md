- **D-LENGTH-DYNAMIC-NATIONAL — FUNCTION LENGTH of a dynamic-length national item is a number of bytes.** This entry speaks
  for COBOL-2014 and COBOL-2023. The LENGTH function counts national characters for an item of usage national (§2023:15.50.4
  RV2). For a dynamic-length elementary item "the current length of argument-1 in bytes is returned" (RV6), and an item can be
  both. Wise Owl COBOL follows RV6, the rule for the narrower case: with `D PIC N DYNAMIC LENGTH USAGE NATIONAL` holding three
  characters, `FUNCTION LENGTH (D)` is 6, and an item of `PIC N(3)` gives 3. For the number of characters, write `FUNCTION
  LENGTH (D (1:))`: a reference-modified operand is not a dynamic-length item, and the result is 3.
  <!--maintainers: Pinned by `conformance:cases/15.50-LENGTH/suite14_dynamic_length_national_item`. -->
