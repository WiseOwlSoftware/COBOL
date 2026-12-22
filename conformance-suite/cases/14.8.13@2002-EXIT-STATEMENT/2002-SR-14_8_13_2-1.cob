      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-1
      *> rules: [2002-SR-14.8.13.2-1, 2014-SR-14.9.13.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.2 SR1 (EXIT statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2966 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITTST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 THRU P2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P1".
       P2.
           DISPLAY "P2" EXIT.
