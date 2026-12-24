      *>--- conformance-case
      *> id: GR-8_8_1_5_1-p1
      *> rules: [GR-8.8.1.5.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-3, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.1.5.1 (Standard-decimal arithmetic). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.8.1.5.1: STANDARD-DECIMAL governs the SUM clause.
      *> 2 ** 130 = 1361129467683753853853498429727072845824 has 40
      *> digits; its 34-digit form ends 727073 followed by six zeros.
      *> Less 7000 it is ...727072993000, which rounds to the same 34
      *> digits, so the addend is 0. Exact native arithmetic gives
      *> 7000 there: the second CTR line of a native twin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMMODE.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "summode.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  N PIC 999 VALUE 130.
       01  WS-T PIC ZZZZ9.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  CTR COLUMN 1 PIC 9(5)
                   SUM (2 ** N) - (2 ** N - 7000).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE 1 TO CTR.
           GENERATE DE-1.
           MOVE CTR TO WS-T.
           DISPLAY "CTR=" WS-T.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
