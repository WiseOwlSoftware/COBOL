      *>--- conformance-case
      *> id: 2014-GR-11_9_4_2-1
      *> rules: [2014-GR-11.9.4.2-1, GR-11.9.5.2-1,
      *>    2002-GR-11.8.4.2-1, 2014-GR-8.8.1.2-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The same rule at the other editions: 2002 11.8.4.2 GR1, 2023
      *> 11.9.5.2 GR1.
      *> §2014:11.9.4.2 GR1 (ARITHMETIC clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NT18SUM.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "nt18sum.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 9 VALUE 2.
       01  WS-E    PIC 9.9(18).
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  CTR COLUMN 1 PIC 9V9(18) SUM WS-A / 7 * 7.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           MOVE CTR TO WS-E.
           DISPLAY "SUM " WS-E.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
