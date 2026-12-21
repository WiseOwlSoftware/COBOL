      *>--- conformance-case
      *> id: AR-15_100_3-5
      *> rules: [AR-15.100.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.100.3 AR5 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Y2YTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CY PIC 9(4).
       01 WS-A  PIC 9(4).
       01 WS-B  PIC 9(4).
       01 WS-C  PIC 9(4).
       01 WS-D  PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE WS-CY =
               FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4))
           COMPUTE WS-A = FUNCTION YEAR-TO-YYYY (5, 50)
           COMPUTE WS-B = FUNCTION YEAR-TO-YYYY (5, 50, WS-CY)
           COMPUTE WS-C = FUNCTION YEAR-TO-YYYY (95, 50)
           COMPUTE WS-D = FUNCTION YEAR-TO-YYYY (95, 50, WS-CY)
           IF WS-A = WS-B
               DISPLAY "MATCH-1"
           ELSE
               DISPLAY "DIFF-1"
           END-IF
           IF WS-C = WS-D
               DISPLAY "MATCH-2"
           ELSE
               DISPLAY "DIFF-2"
           END-IF
           IF FUNCTION MOD (WS-A, 100) = 5
               DISPLAY "YY-OK"
           ELSE
               DISPLAY "YY-BAD"
           END-IF
           STOP RUN.
