- **D-REPORT-SUM-KEYWORD — a bare SUM after a complete addend of a SUM clause at COBOL 2002, where both readings parse.**
  This entry speaks for COBOL 2002. The SUM clause's format repeats `SUM [OF] addend... [UPON ...]` (`§2002:13.16.52.1`;
  "The whole clause is referred to as a SUM clause even though the SUM keyword may appear more than once",
  `§2002:13.16.52.2 SR1`), and a REPOSITORY-declared SUM intrinsic "may be specified in a function-identifier without being
  preceded by the word FUNCTION" (`§2002:12.2.7.3 GR13`). So in `SUM WA SUM (WB * WC) UPON DET2` the second SUM is either a
  second SUM group whose addend is `(WB * WC)` and whose UPON phrase is its own, or the function `SUM(WB * WC)` as a second
  addend of one group that the UPON phrase governs whole; the sums differ (`§2002:13.16.52.3 GR7c`). The 2002 text has no
  rule that chooses. Where only one reading parses the text decides: `SUM WA SUM (WB WC)` is the function, since `(WB WC)`
  is no arithmetic expression (`§2002:8.4.2.2.2 SR4`). **Determination:** where both parse, the second SUM begins a second
  SUM group. The order of precedence gives no answer past the text: GnuCOBOL 3.2 refuses both programs at
  `-std=cobol2002` ("syntax error, unexpected ("). The SUM-group reading is the one COBOL 2014 and 2023 require of every
  bare SUM in a report description entry (`§2014:13.18.54.2 SR9`, `§2023:13.18.54.3 SR9`), so the program means the same
  under every edition Wise Owl COBOL compiles it at. <!-- maintainers: Code sites: `CobolLexerBase.IsReportSumClauseKeyword` (the clause
  reading) and `ReportSumReading` (the function reading where the clause reading does not parse). --> <!-- maintainers: Witnesses:
  `conformance:wiseowl/cases/13.16.52@2002-SUM-CLAUSE/pb7496_sum_keyword_where_both_parse`,
  `conformance:cases/13.16.52@2002-SUM-CLAUSE/pb7496_sum_function_after_addend`. -->
