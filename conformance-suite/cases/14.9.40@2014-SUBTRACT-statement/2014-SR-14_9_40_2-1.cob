      *>--- conformance-case
      *> id: 2014-SR-14_9_40_2-1
      *> rules: [2014-SR-14.9.40.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.40.2 SR1 (SUBTRACT statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0805 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9(20) VALUE 10.
       01 R PIC 9(3)V9(12).
       01 C PIC V9(12) VALUE .5.
       PROCEDURE DIVISION.
      * violating line: identifier-2 counts, 20 + 12 = 32 digits
           SUBTRACT C FROM B GIVING R.
           STOP RUN.
