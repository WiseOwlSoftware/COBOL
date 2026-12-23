      *>--- conformance-case
      *> id: 2014-AR-15_89_2-1-legal
      *> rules: [2014-AR-15.89.2-1, 2014-RV-15.89-T1.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.89.2 AR1 (TRIM function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADJTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "abc".
       01 N PIC 9(3) VALUE 5.
       01 A PIC A(3) VALUE "abc".
       01 R PIC X(20).
       01 T PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION TRIM(A) TO R
           DISPLAY "[" R(1:3) "]"
           STOP RUN.
