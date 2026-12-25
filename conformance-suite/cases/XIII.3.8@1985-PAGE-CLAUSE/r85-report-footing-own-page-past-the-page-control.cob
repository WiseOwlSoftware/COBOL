      *>--- conformance-case
      *> id: r85-report-footing-own-page-past-the-page-control
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.10-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-report-footing-own-page-past-the-page: the
      *> report footing is on line 20, the last line of page 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RFOP0.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  PG   PIC 9.
       01  PG-X REDEFINES PG PIC X.
       01  LN   PIC 99.
       01  LN-X REDEFINES LN PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 5
               LAST DETAIL 12 FOOTING 15.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  RF-1 TYPE RF.
           02  LINE 20 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "R".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "END PAGE " PG-X " LINE " LN-X.
           CLOSE PRT.
           STOP RUN.
