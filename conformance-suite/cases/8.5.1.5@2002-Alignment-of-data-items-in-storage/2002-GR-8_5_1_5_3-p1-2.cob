      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p1-2
      *> rules: [2002-GR-8.5.1.5.3-p1, 2014-GR-13.18.1.3-3,
      *>    2014-GR-8.5.1.5.3-p1, 2014-GR-8.5.1.5.3-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.3 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITRUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1.
          05 G1 GROUP-USAGE BIT.
             10 A1 PIC 1(3) USAGE BIT.
          05 G2 GROUP-USAGE BIT.
             10 A2 PIC 1(5) USAGE BIT.
       01 W2.
          05 B3 PIC 1(3) USAGE BIT.
          05 G3 GROUP-USAGE BIT.
             10 A3 PIC 1(5) USAGE BIT.
       01 W3.
          05 G4 GROUP-USAGE BIT.
             10 A4 PIC 1(3) USAGE BIT.
          05 B5 PIC 1(5) USAGE BIT.
       01 N PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(W1) TO N
           DISPLAY N
           MOVE FUNCTION BYTE-LENGTH(W2) TO N
           DISPLAY N
           MOVE FUNCTION BYTE-LENGTH(W3) TO N
           DISPLAY N
           STOP RUN.
