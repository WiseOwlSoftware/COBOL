      *>--- conformance-case
      *> id: 2002-SR-14_8_12_2-8
      *> rules: [2002-SR-14.8.12.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR8 (EVALUATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(2) VALUE 7.
       01 Y PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
           EVALUATE X
             WHEN < 5 DISPLAY "LOW"
             WHEN > 5 DISPLAY "HIGH"
             WHEN OTHER DISPLAY "FIVE"
           END-EVALUATE
           EVALUATE Y
             WHEN < 5 DISPLAY "LOW"
             WHEN > 5 DISPLAY "HIGH"
             WHEN OTHER DISPLAY "FIVE"
           END-EVALUATE
           STOP RUN.
