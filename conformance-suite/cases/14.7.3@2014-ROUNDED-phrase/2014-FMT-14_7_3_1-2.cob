      *>--- conformance-case
      *> id: 2014-FMT-14_7_3_1-2
      *> rules: [2014-FMT-14.7.3.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.7.3.1 (ROUNDED phrase). A refusal: the rule forbids
      *> line 16 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1639 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF073.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 8.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 0.
       01 G1.
           05 X PIC 9 VALUE 9.
       01 G2.
           05 X PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED MODE IS AWAY-FROM-ZERO TRUNCATION = 3.2
           DISPLAY R(1:1)
           STOP RUN.
