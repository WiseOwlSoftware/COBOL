      *>--- conformance-case
      *> id: 2014-FMT-10_7_1-3
      *> rules: [2014-FMT-10.7.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.7.1 (End markers). A refusal: the rule forbids line 7
      *> of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL0307 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           GOBACK.
       END PROGRAM M1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M2.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM M2.
