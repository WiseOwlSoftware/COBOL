      *>--- conformance-case
      *> id: 2014-SR-14_9_21_2-9
      *> rules: [2014-SR-14.9.21.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.21.2 SR9 (INSPECT statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0846 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.21.2 SR9: refused, two and three characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
           INSPECT S CONVERTING "AB" TO "XYZ"
           DISPLAY "END"
           STOP RUN.
