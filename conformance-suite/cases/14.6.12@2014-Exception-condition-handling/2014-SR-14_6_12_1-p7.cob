      *>--- conformance-case
      *> id: 2014-SR-14_6_12_1-p7
      *> rules: [2014-SR-14.6.12.1-p7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1 p7 (Exception condition handling). A refusal:
      *> the rule forbids line 1 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL0711 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER-ÄB CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USR.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ÄB.
       H-P.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN SECTION.
       M.
           RAISE EXCEPTION EC-USER-ÄB
           DISPLAY "AFTER"
           STOP RUN.
