      *>--- conformance-case
      *> id: AR-15_85_3-4
      *> rules: [AR-15.85.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-25]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.85.3 AR4 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RES PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION STANDARD-COMPARE ("ABC" "ABC") TO WS-RES
           DISPLAY "EQ:" WS-RES
           MOVE FUNCTION STANDARD-COMPARE ("ABC" "ABD") TO WS-RES
           DISPLAY "LT:" WS-RES
           MOVE FUNCTION STANDARD-COMPARE ("ABD" "ABC") TO WS-RES
           DISPLAY "GT:" WS-RES
           STOP RUN.
