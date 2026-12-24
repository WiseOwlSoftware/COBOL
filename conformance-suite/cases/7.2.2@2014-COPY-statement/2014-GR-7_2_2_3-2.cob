      *>--- conformance-case
      *> id: 2014-GR-7_2_2_3-2
      *> rules: [2014-GR-7.2.2.3-2]
      *> files: [INDEF.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.3 GR2 (COPY statement). A refusal: the rule forbids
      *> line 4 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL3620 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2L.
       PROCEDURE DIVISION.
           COPY INDEF OF NOTHERE1.
           STOP RUN.
