      *>--- conformance-case
      *> id: rw85-report-heading-before-first-detail-ok
      *> rules: [1985-GR-XIII.3.10.6-2, 1985-GR-XIII.3.8.4-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of rw85-report-heading-on-first-detail: a report
      *> heading with no NEXT GROUP NEXT PAGE may be on the line before
      *> FIRST DETAIL, line 7 (§1985:XIII.3.10.6 GR2 a.). The first
      *> detail is on line 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RB10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RB10.TXT".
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
           02  LINE 7.
               03  COLUMN 1 PIC XX VALUE "RH".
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
