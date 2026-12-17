      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-3
      *> rules: [2002-SR-14.8.13.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.2 SR3 (EXIT statement). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0710 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITRAI.
       PROCEDURE DIVISION.
           DISPLAY "X".
           EXIT PROGRAM RAISING EXCEPTION EC-SIZE.
       END PROGRAM EXITRAI.
