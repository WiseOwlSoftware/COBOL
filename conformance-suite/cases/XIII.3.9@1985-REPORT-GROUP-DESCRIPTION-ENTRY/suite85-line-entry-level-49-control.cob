      *>--- conformance-case
      *> id: suite85-line-entry-level-49-control
      *> rules: [1985-SR-XIII.3.9.3-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of suite85-line-entry-level-49: the LINE entry
      *> has level 48, the last number of the range of format 2, and
      *> its printable item 49, the last number of format 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85RG2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s85rg2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           48  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
           48  LINE PLUS 1.
               49  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
