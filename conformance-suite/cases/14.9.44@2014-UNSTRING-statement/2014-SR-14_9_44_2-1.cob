      *>--- conformance-case
      *> id: 2014-SR-14_9_44_2-1
      *> rules: [2014-SR-14.9.44.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.2 SR1 (UNSTRING statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1651 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U1L2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(6) VALUE "AB,CD5".
       01 R PIC X(6).
       PROCEDURE DIVISION.
      * violating line
           UNSTRING S DELIMITED BY "," OR 5 INTO R.
           STOP RUN.
