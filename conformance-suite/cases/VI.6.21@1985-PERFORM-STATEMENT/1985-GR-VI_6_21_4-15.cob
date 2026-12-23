      *>--- conformance-case
      *> id: 1985-GR-VI_6_21_4-15
      *> rules: [1985-GR-VI.6.21.4-15]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR15 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR15.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       P0.
           PERFORM IND-SECT.
           PERFORM FIX-SECT.
           STOP RUN.
       FIX-SECT SECTION 10.
       P1.
           DISPLAY "FIXED".
       IND-SECT SECTION 60.
       P2.
           DISPLAY "INDEPENDENT".
