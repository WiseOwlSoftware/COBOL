      *>--- conformance-case
      *> id: 2014-SR-13_18_57_2-5-2
      *> rules: [2014-SR-13.18.57.2-5, 2014-GR-8.5.3.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.2 SR5 (TYPE clause). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1538 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft for 2014-SR-13.18.57.2-5: refusal: USAGE on a group two levels above the TYPE entry
      *> portable: unverified
      *> source-format: fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.

       WORKING-STORAGE SECTION.
       01 N TYPEDEF PIC 9(3).
       01 G USAGE DISPLAY.
          05 H.
             10 F TYPE N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
