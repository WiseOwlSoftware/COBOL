      *>--- conformance-case
      *> id: 2014-SR-14_9_31_2-1
      *> rules: [2014-SR-14.9.31.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.31.2 SR1 (RESUME statement). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0712 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER-A CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESOUT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-A.
       D-P.
           DISPLAY "DECL"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           RAISE EXCEPTION EC-USER-A
           RESUME AT M-Q.
       M-Q.
           DISPLAY "END"
           STOP RUN.
