      *>--- conformance-case
      *> id: SR-8_8_4_4_3-5
      *> rules: [SR-8.8.4.4.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.3 SR5 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "0110".
       01 WS-B PIC X(4) VALUE "0120".
       PROCEDURE DIVISION.
           IF WS-A IS BOOLEAN
              DISPLAY "A BOOLEAN"
           ELSE
              DISPLAY "A NOT BOOLEAN"
           END-IF
           IF WS-B IS BOOLEAN
              DISPLAY "B BOOLEAN"
           ELSE
              DISPLAY "B NOT BOOLEAN"
           END-IF
           IF WS-B IS NOT BOOLEAN
              DISPLAY "B NEG OK"
           END-IF
           STOP RUN.
