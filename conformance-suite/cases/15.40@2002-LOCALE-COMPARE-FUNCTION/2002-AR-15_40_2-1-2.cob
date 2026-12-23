      *>--- conformance-case
      *> id: 2002-AR-15_40_2-1-2
      *> rules: [2002-AR-15.40.2-1, 2014-AR-15.47.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.40.2 AR1 (LOCALE-COMPARE function). A refusal: the
      *> rule forbids line 13 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft (refusal): 2002-AR-15.40.2-1 (§2002:15.40.2 AR1). Argument-1
      *> shall be class alphabetic, alphanumeric or national; a numeric
      *> item (PIC 9(4)) is none of them. The control (-control.cob)
      *> differs only in argument-1's class and compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM PIC 9(4) VALUE 1234.
       01 TXT PIC X(4) VALUE "1234".
       01 R   PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE(NUM TXT) TO R
           STOP RUN.
