      *>--- conformance-case
      *> id: occurs-report-depending-after-a-line
      *> rules: [SR-13.18.38.3-27, 2014-SR-13.18.38.2-27,
      *>    2002-SR-13.16.36.2-24]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of occurs-report-depending-followed-by-a-line:
      *> the two LINE entries stand in the other order, so no entry
      *> follows the one with the DEPENDING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRFLO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrflo.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "Q".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING ON N
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
