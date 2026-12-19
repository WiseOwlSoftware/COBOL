      *>--- conformance-case
      *> id: SR-14_9_13_3-6
      *> rules: [SR-14.9.13.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.13.3 SR6 (EVALUATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B0 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           EVALUATE TRUE
             WHEN B1 B-AND B0
               DISPLAY "A-WRONG"
             WHEN B1 B-OR B0
               DISPLAY "A-OK"
             WHEN OTHER
               DISPLAY "A-NONE"
           END-EVALUATE
           EVALUATE B1 B-AND B0
             WHEN TRUE
               DISPLAY "B-WRONG"
             WHEN FALSE
               DISPLAY "B-OK"
           END-EVALUATE
           EVALUATE B0
             WHEN B1 B-AND B0
               DISPLAY "C-OK"
             WHEN OTHER
               DISPLAY "C-WRONG"
           END-EVALUATE
           STOP RUN.
