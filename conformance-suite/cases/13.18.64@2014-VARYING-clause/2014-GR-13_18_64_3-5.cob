      *>--- conformance-case
      *> id: 2014-GR-13_18_64_3-5
      *> rules: [2014-GR-13.18.64.3-5]
      *> accept: [2014]
      *> requires: [2014-A.4.10, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.64.3 GR5 (VARYING clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-13.18.64.3-5: a noninteger VARYING value in a
      *> control footing raises EC-REPORT-VARYING at TERMINATE
       >>TURN EC-REPORT-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44G5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s44g5.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-V.
       WORKING-STORAGE SECTION.
       01  WS-F    PIC 9V9 VALUE 1.5.
       REPORT SECTION.
       RD  R-V CONTROL IS FINAL.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING K FROM WS-F
                   SOURCE K.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VX SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-VARYING.
       VX-P.
           DISPLAY "RAISED " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRT.
           INITIATE R-V.
           GENERATE DET.
           DISPLAY "GENERATED".
           TERMINATE R-V.
           DISPLAY "AFTER TERMINATE".
           CLOSE PRT.
           STOP RUN.
