      *>--- conformance-case
      *> id: 2014-FMT-13_18_52_1
      *> rules: [2014-FMT-13.18.52.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.52.1 (SIGN clause). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.52.1: LEADING or TRAILING is a required choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) SIGN IS SEPARATE CHARACTER.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -12 TO A.
           DISPLAY "OK".
           STOP RUN.
