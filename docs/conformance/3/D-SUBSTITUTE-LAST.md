- **D-SUBSTITUTE-LAST — SUBSTITUTE — one pass over argument-1, and the occurrence LAST names (§2023:15.87.4 RV3, RV4).** This entry
  speaks for COBOL-2023, the edition that has the function. **(1) One pass.** RV4 says of a second and later pair that "the execution
  starts from the first character position following the previous substitution". It can be read as one whole pass over the text for
  each pair. That pass would start again at the first character and would match text an argument-3 supplied, where RV3 speaks
  of the occurrences of argument-2 in argument-1. **Determination:** argument-1 is read once from left to right; at each position the pairs are
  tried in their order, and what a substitution supplied is not read again. `SUBSTITUTE ("xy" "x" "y" "y" "x")` is yx. **(2) LAST.** Under LAST "only
  the last occurrence of argument-2 shall be substituted" (RV3 b). In "aaa" the string "aa" stands at 1 and at 2. The scan of
  RV3 goes past an occurrence because it was substituted, and under LAST the one at 1 is not. FIND-STRING, which uses the same words, reports 2.
  The text does not say whether occurrences that overlap count. **Determination:** the last occurrence is the rightmost one, whether or not it
  overlaps another, so `SUBSTITUTE ("aaa" LAST "aa" "b")` is ab. FIRST and the form without a keyword take the leftmost occurrence and are not
  affected. The LAST of FIND-STRING names the same occurrence. <!-- maintainers: Code: `TextFunctions.Substitute`, `TextFunctions.FindString`. Witnesses:
  `conformance:cases/15.87.4-Returned-value-rules/substitute_pairs_one_pass` and
  `conformance:wiseowl/cases/15.87.4-Returned-value-rules/pb9202_substitute_last_overlapping`. -->
