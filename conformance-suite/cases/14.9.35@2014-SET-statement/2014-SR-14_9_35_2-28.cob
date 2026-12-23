      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-28
      *> rules: [2014-SR-14.9.35.2-28]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.2 SR28 (SET statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1668 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR28GRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 P USAGE POINTER.
       01 G TYPE T.
       PROCEDURE DIVISION.
           SET G TO LOCALE LC_ALL
           STOP RUN.
