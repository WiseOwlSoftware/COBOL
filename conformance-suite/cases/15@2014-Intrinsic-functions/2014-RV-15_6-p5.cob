      *>--- conformance-case
      *> id: 2014-RV-15_6-p5
      *> rules: [2014-RV-15.6-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 p5 (Intrinsic functions). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1533 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r34 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 PX PIC X(3).
       01 A TYPE T.
       01 B TYPE T.
       01 C PIC X(3).
       PROCEDURE DIVISION.
           MOVE "ABC" TO PX OF A
           MOVE FUNCTION REVERSE (A) TO B
           DISPLAY "DONE"
           STOP RUN.
