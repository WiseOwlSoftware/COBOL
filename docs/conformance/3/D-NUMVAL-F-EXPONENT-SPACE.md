- **D-NUMVAL-F-EXPONENT-SPACE — NUMVAL-F — a space inside the exponent's `n` is ignored from 2014 (§2023:15.69.3 AR5 · §2023:15.95.4 RV1b 1).**
  §2023:15.69.3 AR5 says "Leading and trailing spaces in argument-1 are ignored. Embedded spaces in argument-1 are
  ignored except between the first numeric digit and the last digit that precedes a letter 'E'". The except-clause
  spans the significand alone, so a space between two digits of the exponent is ignored and the digits on either
  side are one `n`: `FUNCTION TEST-NUMVAL-F("1E+1 234")` is 0, and `"1E+1 2345"` has a five-digit exponent whose
  fifth digit, at 9, is the character in error. §2023:15.95.4 RV1b 1 ("if one or more spaces are embedded within a
  string of numeric characters, the returned value is the position of the first non-space character following the
  spaces") is a leg of RV1b, which applies only to content that does not conform; it reports a space inside the
  significand (`"0 1E+2"` → 3, the standard's own example) and does not reach a space AR5 ignores. The figure of
  AR1 draws `n` as one metavariable, but AR5 is the rule that says which embedded spaces the content may hold. COBOL-2002
  has no AR5 (§2002:15.56.2 AR1's figure admits spaces only around `n`), so at `--std 2002` a space ends `n` and
  `"1E+1 234"` is 6 (`DialectBehavior.NumvalFExponentRules`, VCR row 7.141). GnuCOBOL 3.2 answers the same at
  2023. Implemented at the exponent loop in `CobolIntrinsics.Exact.cs#NvfScan` (kb/Work PB7481); pinned by
  `conformance:cases/15.95.4-Returned-value-rule/pb256_test_numval_f_spaces` and
  `conformance:cases/15.77@2002-TEST-NUMVAL-F-FUNCTION/pb7481_testnumvalf_exponent_space_2002`.
