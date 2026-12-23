      *>--- conformance-case
      *> id: 2014-SR-14_9_44_2-3
      *> rules: [2014-SR-14.9.44.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.2 SR3 (UNSTRING statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2306 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U3S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AB,C".
       01 S PIC N(4) VALUE N"AB,C".
       01 R PIC X(4).
       PROCEDURE DIVISION.
      * violating line
           UNSTRING S INTO R.
           STOP RUN.
