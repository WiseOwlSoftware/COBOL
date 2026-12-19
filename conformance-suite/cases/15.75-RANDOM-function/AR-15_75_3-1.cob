      *>--- conformance-case
      *> id: AR-15_75_3-1
      *> rules: [AR-15.75.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.75.3 AR1 (RANDOM function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEED PIC 9(4) VALUE 1234.
       01 R    USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION RANDOM (SEED)
           IF R >= 0 AND R < 1
               DISPLAY "SEED OK"
           ELSE
               DISPLAY "SEED BAD"
           END-IF
           COMPUTE R = FUNCTION RANDOM (7)
           IF R >= 0 AND R < 1
               DISPLAY "LITERAL OK"
           ELSE
               DISPLAY "LITERAL BAD"
           END-IF
           COMPUTE R = FUNCTION RANDOM
           IF R >= 0 AND R < 1
               DISPLAY "NEXT OK"
           ELSE
               DISPLAY "NEXT BAD"
           END-IF
           STOP RUN.
