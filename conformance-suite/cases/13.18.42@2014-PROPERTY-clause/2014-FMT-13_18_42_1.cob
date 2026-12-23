      *>--- conformance-case
      *> id: 2014-FMT-13_18_42_1
      *> rules: [2014-FMT-13.18.42.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.1 (PROPERTY clause). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1941 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.42.1: the property options precede FINAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. C.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X PROPERTY IS FINAL WITH NO GET.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM P.
