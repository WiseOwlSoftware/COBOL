      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p4-2
      *> rules: [2002-SR-8.4.5-p4, 2014-SR-14.9.27.2-11, SR-8.4.6.1-p3,
      *>    2014-SR-14.4-p1, 2014-SR-8.4.5-p4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p4 (References). A refusal: the rule forbids line
      *> 13 of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1639 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERP"
           STOP RUN.
       OUT-ONLY.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       IN-MAIN.
           PERFORM OUT-ONLY
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
