      *>--- conformance-case
      *> id: 2002-SR-14_8_16_2-2
      *> rules: [2002-SR-14.8.16.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR2 (GO TO statement). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2967 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTOT.
       PROCEDURE DIVISION.
       P1.
           GO TO P2 DISPLAY "X".
       P2.
           DISPLAY "DONE".
           STOP RUN.
