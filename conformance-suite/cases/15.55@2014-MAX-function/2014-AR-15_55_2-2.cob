      *>--- conformance-case
      *> id: 2014-AR-15_55_2-2
      *> rules: [2014-AR-15.55.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.55.2 AR2 (MAX function). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R072MIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N(2) VALUE N"AB".
       01 B PIC X(2) VALUE "AC".
       PROCEDURE DIVISION.
       MAIN.
           IF FUNCTION MAX(A B) = N"AC"
               DISPLAY "OK"
           END-IF
           STOP RUN.
