      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-6
      *> rules: [2002-SR-14.8.13.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.2 SR6 (EXIT statement). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2103 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITLAST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "HELLO".
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END PROGRAM EXITLAST.
