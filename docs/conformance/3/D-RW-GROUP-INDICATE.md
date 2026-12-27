- **D-RW-GROUP-INDICATE — Report Writer: which GENERATE is the first occasion of a GROUP INDICATE clause (2002, 2014 and 2023)**.
  §2023:13.18.28.4 GR1: "The GROUP INDICATE clause has the same effect as a PRESENT WHEN clause where the associated condition is true only on the first
  occasion that a GENERATE is issued for the current detail group after any of the following events": an INITIATE, a page advance, a control break. The 2002
  and 2014 texts are the same (13.16.26.3 GR1; 13.18.28.3 GR1). With a false condition "the effect on processing is as though the entry were omitted from the
  description of the report group" (§2023:13.18.41.4 GR2 b): its LINE clause takes no line, the page fit test does not count it, and it is not added into a
  sum counter (§2023:13.18.54.4 GR11). The text leaves two occasions open.
  **(a) The page advance that the detail's own page fit test takes.** The GENERATE was issued before that page advance, so read to the letter it is not issued "after"
  it. **Choice: it is the first occasion.** §2023:13.18.28.1 says what the clause is for: the item "is printed only on the first occurrence of its
  report group after execution of an INITIATE statement, or after a control break or page advance", and this detail is the first on the new page. Read to the letter, the first
  detail of every page that overflows would lack the indication and the second would have it. The order that follows:
  - the page fit test is asked of the entries present on the old page, so without the indicated ones; an entry omitted there cannot itself cause the advance, and
    a detail whose every line is omitted prints nothing and takes no page advance;
  - after the advance the indicated entries are present, and which LINE clause is the first is decided again;
  - the entry is added into the sum counters that name it, because it is printed. The addition takes place with the detail's other additions, when the
    group is processed (§2023:13.18.54.4 GR7), before the page advance.
  **(b) GENERATE report-name.** "Execution of a GENERATE report-name-1 statement results in the same processing as for a GENERATE data-name statement for the same
  report, except that no detail is printed" (§2023:14.9.16.4 GR2), and it names no detail. **Choice: it is an occasion of the detail it processes.** A sum of
  indicated entries then has the same value in a summary report as in the detail report, and a GENERATE of the detail after it is not the first.
  At `--std 85` neither question arises for a line or a sum: the clause "causes the SOURCE or VALUE clause to be ignored and spaces supplied"
  (§1985:XIII.3.13.4 GR1), so the entry keeps its line, and a SUM clause cannot name it (§1985:XIII.3.19.3 SR1). The indication is printed at "the first
  presentation of the detail report group" after a page advance, and a GENERATE report-name presents none.
  In code: `ReportGroup.SetGroupIndicated`, `ReportGroupPresentation.IndicatedWhenPrinted`, `CobolReport.GenerateCore`. <!-- maintainers: Witnesses:
  `conformance:cases/13.18.28@2014-GROUP-INDICATE-clause/2014-GR-13_18_28_3-1` (the rule),
  `conformance:cases/13.18.28-GROUP-INDICATE/pb5495_group_indicate_only_line` and
  `conformance:cases/XIII.3.13@1985-GROUP-INDICATE-CLAUSE/pb5495_group_indicate_only_line_85` (the line, from 2002 and at 1985),
  `conformance:wiseowl/cases/13.18.28-GROUP-INDICATE/pb9166_group_indicate_occasions` (a, b) and
  `conformance:wiseowl/cases/13.18.28-GROUP-INDICATE/pb9166_group_indicate_line_and_suppress` (a, with SUPPRESS and a sum in another report). -->
