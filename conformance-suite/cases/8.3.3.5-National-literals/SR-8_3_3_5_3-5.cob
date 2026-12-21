      *>--- conformance-case
      *> id: SR-8_3_3_5_3-5
      *> rules: [SR-8.3.3.5.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.5.3 SR5 (National literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-ITEM PIC N(3) USAGE NATIONAL VALUE ALL N" ".
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH(NX"") = 0
              DISPLAY "LENGTH ZERO"
           ELSE
              DISPLAY "LENGTH NONZERO"
           END-IF
           IF N-ITEM = NX""
              DISPLAY "EQUAL SPACES"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
