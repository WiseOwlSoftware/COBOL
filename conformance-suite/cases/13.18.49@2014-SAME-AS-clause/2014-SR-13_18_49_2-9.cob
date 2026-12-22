      *>--- conformance-case
      *> id: 2014-SR-13_18_49_2-9
      *> rules: [2014-SR-13.18.49.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.49.2 SR9 (SAME AS clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1555 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D49SIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC S9(3).
       01  OUTER SIGN IS LEADING SEPARATE.
           05  MID.
               10  W SAME AS SRC.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
