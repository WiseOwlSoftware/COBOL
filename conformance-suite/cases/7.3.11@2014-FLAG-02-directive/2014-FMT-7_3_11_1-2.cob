      *>--- conformance-case
      *> id: 2014-FMT-7_3_11_1-2
      *> rules: [2014-FMT-7.3.11.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.11.1 (FLAG-02 directive). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1622 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-02 I-O-STATUS-07 I-O-STATUS-07
       01 R PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
           DISPLAY R(1:1).
           STOP RUN.
