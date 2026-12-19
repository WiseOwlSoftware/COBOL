      *>--- conformance-case
      *> id: SR-8_8_4_4_3-6
      *> rules: [SR-8.8.4.4.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.3 SR6 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-ITEM PIC S9(3) VALUE 5.
       PROCEDURE DIVISION.
           IF NUM-ITEM IS IN-ARITHMETIC-RANGE
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "NOT IN RANGE"
           END-IF
           STOP RUN.
