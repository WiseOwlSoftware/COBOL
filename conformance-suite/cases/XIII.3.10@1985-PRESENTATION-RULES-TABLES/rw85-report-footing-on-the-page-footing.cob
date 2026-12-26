      *>--- conformance-case
      *> id: rw85-report-footing-on-the-page-footing
      *> rules: [1985-GR-XIII.3.10.10-1,
      *>    GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the integers of the PAGE clause, the LINE NUMBER
      *>    clauses and the NEXT GROUP clauses are in the source"}
      *> control: rw85-footings-within-the-limits-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.10 GR1 a.: after a page footing on the page,
      *> "the first line number on which the report footing report
      *> group can be presented is one greater than the final LINE-
      *> COUNTER setting established by the page footing report group",
      *> here 17. §2023:13.18.57.4 GR7 g) (§2014:13.18.57.3 GR7,
      *> §2002:13.16.55.3 GR7) gives the same limit: "the line following
      *> the last line of the page footing, if specified". The line
      *> after FOOTING is 15, so the page footing alone forbids it. The
      *> report footing is on line 16. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RE01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RE01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  TYPE PF.
           02  LINE 16.
               03  COLUMN 1 PIC XX VALUE "PF".
       01  TYPE RF.
<<         02  LINE 16.
               03  COLUMN 1 PIC XX VALUE "RF".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
