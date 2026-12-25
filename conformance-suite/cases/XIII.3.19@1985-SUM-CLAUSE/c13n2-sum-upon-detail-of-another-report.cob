      *>--- conformance-case
      *> id: c13n2-sum-upon-detail-of-another-report
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13n2-sum-upon-detail-of-another-report-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.3 SR2: "Data-name-1 must be the name of a detail
      *> report group described in the same report as the control footing
      *> report group in which the SUM clause appears."
      *> The detail that UPON names is described in the other report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2952B6E19.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2s.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORTS ARE R-1 R-2.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 99 VALUE 7.
       01 WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT 20.
       01 DET-A TYPE DE LINE PLUS 1.
          02 D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01 TYPE CF FINAL LINE PLUS 1.
<<        02 COLUMN 1 PIC 999 SUM WS-A UPON DET-B.
       RD R-2 PAGE LIMIT 20.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
