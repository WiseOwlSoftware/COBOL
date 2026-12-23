      *>--- conformance-case
      *> id: 2014-GR-7_3_9_3-2
      *> rules: [2014-GR-7.3.9.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.9.3 GR2 (DEFINE directive). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1619 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE V AS 1
       >>DEFINE V OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OFF1.
       PROCEDURE DIVISION.
       >>IF V = 1
           DISPLAY "X"
       >>END-IF
           STOP RUN.
