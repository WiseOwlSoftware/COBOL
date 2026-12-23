      *>--- conformance-case
      *> id: 2014-FMT-13_18_64_1
      *> rules: [2014-FMT-13.18.64.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.64.1 (VARYING clause). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1941 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3).
       01 N PIC 9.
       01 T.
          05 E PIC 9 OCCURS 3 VARYING I BY 1 FROM 1.
       PROCEDURE DIVISION.
       M.
           IF N = 9
               VALIDATE T
           END-IF.
           DISPLAY "OK".
           STOP RUN.
