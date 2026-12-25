      *>--- conformance-case
      *> id: rw85-headings-within-the-limits-ok
      *> rules: [1985-GR-XIII.3.10.7-1, 1985-GR-XIII.3.10.7-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of rw85-page-heading-on-the-report-heading and
      *> rw85-page-heading-on-first-detail: the page heading is on line
      *> 7, after the report heading on line 2 (§1985:XIII.3.10.7 GR1)
      *> and before FIRST DETAIL 8 (GR2). The first detail is on line
      *> 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RB00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RB00.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH.
           02  LINE 2.
               03  COLUMN 1 PIC XX VALUE "RH".
       01  TYPE PH.
           02  LINE 7.
               03  COLUMN 1 PIC XX VALUE "PH".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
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
