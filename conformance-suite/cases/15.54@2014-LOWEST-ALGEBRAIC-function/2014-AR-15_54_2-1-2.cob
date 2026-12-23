      *>--- conformance-case
      *> id: 2014-AR-15_54_2-1-2
      *> rules: [2014-AR-15.54.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.54.2 AR1 (LOWEST-ALGEBRAIC function). A refusal: the
      *> rule forbids line 11 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1516 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D072LOW1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AN PIC X(5) VALUE "ABCDE".
       01 NV PIC S9(4)V99 VALUE -12.50.
       01 R PIC S9(9).
       01  R-E PIC -(9)9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION LOWEST-ALGEBRAIC(FUNCTION LENGTH(AN))
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
