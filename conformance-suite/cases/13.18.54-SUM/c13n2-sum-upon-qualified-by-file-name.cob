      *>--- conformance-case
      *> id: c13n2-sum-upon-qualified-by-file-name
      *> rules: [SR-13.18.54.3-7, 2014-SR-13.18.54.2-7,
      *>    1985-SR-XIII.3.5.3-3]
      *> flag: {kind: syntax, at: [85, 2014, 2023]}
      *> control: c13n2-sum-upon-qualified-by-file-name-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR7: "Data-name-2 shall be the name of a detail.
      *> It may be qualified only by a report-name." (§2014:13.18.54.2 SR7
      *> says the same.)
      *> The detail is qualified by the file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C217F1F5B0.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2s.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 99 VALUE 7.
       01 WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT 20.
       01 DET-A TYPE DE LINE PLUS 1.
          02 D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01 TYPE CF FINAL LINE PLUS 1.
<<        02 COLUMN 1 PIC 999 SUM WS-A UPON DET-A OF RPT.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
