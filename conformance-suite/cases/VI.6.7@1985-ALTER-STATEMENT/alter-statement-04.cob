      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VI_6_7_3-2
      *> rules: [1985-SR-VI.6.7.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.7.3 SR2 (THE ALTER STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P0.
           ALTER P1 TO PROCEED TO P3.
       P1.
           GO TO P2.
       P2.
           DISPLAY "NOT ALTERED".
           EXIT PROGRAM.
       P3.
           DISPLAY "ALTERED TO P3".
           EXIT PROGRAM.
       END PROGRAM ALTTST.
