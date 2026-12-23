      *>--- conformance-case
      *> id: 2014-SR-13_10_2-3
      *> rules: [2014-SR-13.10.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.10.2 SR3 (Constant entry). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 K CONSTANT AS BYTE-LENGTH OF E (I).
       PROCEDURE DIVISION.
           DISPLAY K
           STOP RUN.
