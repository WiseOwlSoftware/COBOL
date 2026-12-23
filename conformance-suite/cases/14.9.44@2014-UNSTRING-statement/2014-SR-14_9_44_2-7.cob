      *>--- conformance-case
      *> id: 2014-SR-14_9_44_2-7
      *> rules: [2014-SR-14.9.44.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.2 SR7 (UNSTRING statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1651 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U7D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(6) VALUE "AB,CD5".
       01 R PIC X(6).
       01 D PIC X.
       PROCEDURE DIVISION.
      * violating line
           UNSTRING S INTO R DELIMITER IN D.
           STOP RUN.
