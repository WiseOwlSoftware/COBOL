      *>--- conformance-case
      *> id: SR-14_9_13_3-2
      *> rules: [SR-14.9.13.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.13.3 SR2 (EVALUATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           EVALUATE A ALSO B
             WHEN 1 ALSO 1
               DISPLAY "ONE-ONE"
             WHEN 1 ALSO 2
               DISPLAY "ONE-TWO"
             WHEN OTHER
               DISPLAY "OTHER"
           END-EVALUATE
           EVALUATE TRUE ALSO A ALSO B
             WHEN B = 1 ALSO ANY ALSO ANY
               DISPLAY "WRONG"
             WHEN B = 2 ALSO 1 ALSO ANY
               DISPLAY "TRUE-ONE-ANY"
             WHEN OTHER
               DISPLAY "NONE"
           END-EVALUATE
           STOP RUN.
