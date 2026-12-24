      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_1-1
      *> rules: [2014-GR-8.8.1.3.1.3.1-1]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.3.1.3.1 GR1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNA.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 1000000000000000000000000000002.
       01 B PIC 9(31) VALUE 1000000000000000000000000000003.
       01 X PIC 9(31) VALUE 1000000000000000000000000000002.
       PROCEDURE DIVISION.
      *> A + .5 is a tie at the 31st digit: away from zero gives
      *> ...003 (nearest-even would give ...002).
           IF A + .5 = B DISPLAY "IMPLIED EQ-B"
           ELSE DISPLAY "IMPLIED NE-B" END-IF
           IF A + .5 = X DISPLAY "IMPLIED EQ-A"
           ELSE DISPLAY "IMPLIED NE-A" END-IF
           CALL "SGNASP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNASP.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 1000000000000000000000000000002.
       01 B PIC 9(31) VALUE 1000000000000000000000000000003.
       PROCEDURE DIVISION.
           IF A + .5 = B DISPLAY "WRITTEN EQ-B"
           ELSE DISPLAY "WRITTEN NE-B" END-IF
           GOBACK.
       END PROGRAM SGNASP.
       END PROGRAM SGNA.
