      *>--- conformance-case
      *> id: r85-report-heading-own-page-above-the-heading-control
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.6-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-report-heading-own-page-above-the-heading:
      *> the report heading is on line 3, the HEADING line. The detail
      *> is on page 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RHOP3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RHOP3.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH NEXT GROUP NEXT PAGE.
           02  LINE 3.
               03  COLUMN 1 PIC XX VALUE "RH".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO WS-LC.
           DISPLAY "PAGE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
