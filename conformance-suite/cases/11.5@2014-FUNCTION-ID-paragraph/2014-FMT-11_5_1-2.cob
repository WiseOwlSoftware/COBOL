      *>--- conformance-case
      *> id: 2014-FMT-11_5_1-2
      *> rules: [2014-FMT-11.5.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.5.1 (FUNCTION-ID paragraph). A refusal: the rule
      *> forbids line 1 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       FUNCTION-ID. F1 PROTOTYPE AS "Q".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "OK".
       END PROGRAM M1.
