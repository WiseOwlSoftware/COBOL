      *>--- conformance-case
      *> id: 2014-SR-14_2_2-7
      *> rules: [2014-SR-14.2.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.2 SR7 (Procedure division structure). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0858 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.2.2-7: the level-1 name EC-ALL in RAISING is
      *> refused
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44S7M.
       PROCEDURE DIVISION.
           CALL "S44S7"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM S44S7M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44S7.
       PROCEDURE DIVISION RAISING EC-ALL.
           GOBACK.
       END PROGRAM S44S7.
