      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-2
      *> rules: [2014-SR-14.9.4.2-2, SR-14.9.4.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-14_9_4_2-2-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR2 (CALL statement). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7736 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2Z.
       PROCEDURE DIVISION.
       MAIN.
<<         CALL ""
           DISPLAY "CALLED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2S.
       PROCEDURE DIVISION.
       S1.
           GOBACK.
       END PROGRAM SR2S.
       END PROGRAM SR2Z.
