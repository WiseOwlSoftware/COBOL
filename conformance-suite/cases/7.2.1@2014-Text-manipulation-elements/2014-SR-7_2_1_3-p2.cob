      *>--- conformance-case
      *> id: 2014-SR-7_2_1_3-p2
      *> rules: [2014-SR-7.2.1.3-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.1.3 p2 (Text manipulation elements). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1641 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The two equal signs of an opening delimiter written with a
      *> space between them are no pseudo-text delimiter: COBOL1641.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTSPC.
       PROCEDURE DIVISION.
           REPLACE = =ZZ== BY ==DISPLAY==.
           DISPLAY "OK".
           STOP RUN.
