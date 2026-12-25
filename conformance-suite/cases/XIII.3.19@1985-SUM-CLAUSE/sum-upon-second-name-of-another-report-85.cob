      *>--- conformance-case
      *> id: sum-upon-second-name-of-another-report-85
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: sum-upon-second-name-of-another-report-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.3 SR2: "Data-name-1 must be the name of a
      *> detail report group described in the same report as the control
      *> footing report group in which the SUM clause appears."
      *> DET-A, the first name of the UPON phrase, complies; DET-C, the
      *> second, is a detail of the report R-2. Fails if only the first
      *> name of the phrase is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPON2RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UPON2RP.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R-1 R-2.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL PAGE LIMIT 20.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  DET-B TYPE DE LINE PLUS 1.
           02  COLUMN 4 PIC 99 SOURCE WS-A.
       01  TYPE CF FINAL LINE PLUS 1.
<<         02  COLUMN 1 PIC 999 SUM WS-A UPON DET-A DET-C.
       RD  R-2 PAGE LIMIT 20.
       01  DET-C TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
