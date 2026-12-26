      *>--- conformance-case
      *> id: c13r-line-clause-repeated-legal
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>     SR-13.18.35.3-6, 2002-SR-13.16.33.2-10,
      *>    2014-SR-13.18.35.2-10, SR-13.18.35.3-10]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the rule whose violation is the
      *> flagged test c13r-line-paged-lines-overlap-flagged: that test is
      *> this report with the later line moved between the repetitions of
      *> the group of lines before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLNVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rlovl.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DE.
           03  LINE 7 OCCURS 2 TIMES STEP 2.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 10.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
