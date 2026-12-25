      *>--- conformance-case
      *> id: line-clause-two-levels-below-a-line-clause-85-control
      *> rules: [1985-SR-XIII.3.15.3-2, 1985-SR-XIII.3.9.3-9]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> line-clause-two-levels-below-a-line-clause-85: only the
      *> entry of level 01 has a LINE NUMBER clause. The detail is on
      *> line 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607LLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607LLC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DE-1 TYPE DE LINE 5.
           02  USAGE IS DISPLAY.
               03  COLUMN 1 PIC X VALUE "A".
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
