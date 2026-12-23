      *>--- conformance-case
      *> id: 2014-SR-14_9_11_2-1-3
      *> rules: [2014-SR-14.9.11.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.11.2 SR1 (DIVIDE statement). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51A2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       01 R PIC 9(4).
       01 E PIC Z9.
       01 G.
          05 G1 PIC 9(2) VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO E GIVING R
           STOP RUN.
