      *>--- conformance-case
      *> id: GR-15_3_3_2-p5
      *> rules: [GR-15.3.3.2-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3.3.2 (Common time formats). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2023 with COBOL1631 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2023 new-10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMAFM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(12).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss,s" 1) TO R
           STOP RUN.
