      *>--- conformance-case
      *> id: 2014-AR-15_54_2-3
      *> rules: [2014-AR-15.54.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.54.2 AR3 (LOWEST-ALGEBRAIC function). A refusal: the
      *> rule forbids line 11 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1516 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D072STD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-32.
       01 G PIC S9(4).
       PROCEDURE DIVISION.
       MAIN.
           IF FUNCTION LOWEST-ALGEBRAIC(F) < 0
               DISPLAY "NEGATIVE"
           END-IF
           STOP RUN.
