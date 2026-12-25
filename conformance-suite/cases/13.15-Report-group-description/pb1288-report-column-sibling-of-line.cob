      *>--- conformance-case
      *> id: pb1288-report-column-sibling-of-line
      *> rules: [SR-13.15.3-9, SR-13.18.14.3-3, 2014-SR-13.15.2-9,
      *>    2014-SR-13.18.14.2-3, 2002-SR-13.13.2-9,
      *>    2002-SR-13.16.14.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1288-report-column-sibling-of-line-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR3: "The entry shall also contain a LINE
      *> clause or shall be subordinate to an entry containing a LINE
      *> clause." (§2002:13.16.14.2 SR3, §2014:13.18.14.2 SR3;
      *> §2023:13.15.3 SR9 states it for the entry.)
      *> The second entry with a COLUMN clause follows the entry with
      *> the LINE clause and has its level-number: it is subordinate to
      *> the level 1 entry only, which has no LINE clause. A compiler
      *> that asks whether a LINE clause came earlier in the report
      *> group accepts it. (kb/Work PB1288)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSIB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "colsib.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X SOURCE W-A.
<<         03  COLUMN 10 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
