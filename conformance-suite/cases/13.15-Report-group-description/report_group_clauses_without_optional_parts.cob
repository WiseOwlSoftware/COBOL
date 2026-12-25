      *>--- conformance-case
      *> id: report_group_clauses_without_optional_parts
      *> rules: [FMT-13.15.2, 2014-FMT-13.15.1, 2002-FMT-13.13.1, 2002-SR-13.16.61.2-5, 2014-SR-13.18.63.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.2: DISPLAY and NATIONAL without USAGE IS, BLANK
      *> without WHEN, GROUP without INDICATE, and OCCURS with neither
      *> of TO, DEPENDING and STEP, with TIMES and without it.
      *> The lines show in LINE-COUNTER (§2023:13.18.38.4 GR10). The
      *> report is not divided into pages, so the first line is 1.
      *> GENERATE 1: 2 lines, 1 and 1 (W-D): 4. GENERATE 2: 2, 1 and
      *> 3: 10. S1 is 5 + 7 = 12.
      *> Fails if a short form is refused or OCCURS does not repeat.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGSHORT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RGSHORT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-N PIC 9 VALUE 5.
       01  W-D PIC 9 VALUE 1.
       01  E PIC ZZ9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  D1 TYPE DETAIL.
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X VALUE "A".
           02  LINE PLUS 1.
               03  K1 PIC 9 DISPLAY COLUMN 1 SOURCE W-N.
               03  PIC N(2) NATIONAL COLUMN 5 VALUE N"XY".
               03  PIC 9 BLANK ZERO COLUMN 12 SOURCE W-N.
               03  PIC 9 COLUMN 15 SOURCE W-N GROUP.
               03  PIC X COLUMN 20 VALUE "C" OCCURS 2 STEP 3.
           02  LINE PLUS 1 OCCURS 1 TO 3 DEPENDING W-D.
               03  COLUMN 1 PIC X VALUE "B".
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  S1 PIC 9(3) COLUMN 1 SUM K1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO E.
           DISPLAY "LINE " E.
           MOVE 7 TO W-N.
           MOVE 3 TO W-D.
           GENERATE D1.
           MOVE LINE-COUNTER TO E.
           DISPLAY "LINE " E.
           MOVE S1 TO E.
           DISPLAY "SUM  " E.
           TERMINATE R1.
           CLOSE F1.
           STOP RUN.
