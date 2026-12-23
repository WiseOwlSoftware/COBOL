      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p3-2
      *> rules: [2002-GR-8.5.1.5.3-p3, 2014-GR-8.5.1-p2,
      *>    2014-GR-8.5.1.5.3-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.3 p3 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITBASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1 PIC X VALUE X"41".
       01 B1 PIC 1(4) USAGE BIT BASED.
       01 G GROUP-USAGE BIT BASED.
          05 G1 PIC 1(4).
          05 G2 PIC 1(4).
       PROCEDURE DIVISION.
           SET ADDRESS OF B1 TO ADDRESS OF X1
           SET ADDRESS OF G TO ADDRESS OF X1
           IF B1 = B"0100"
               DISPLAY "ITEM FIRST BIT"
           ELSE
               DISPLAY "ITEM MISPLACED"
           END-IF
           IF G1 = B"0100" AND G2 = B"0001"
               DISPLAY "GROUP FIRST BIT"
           ELSE
               DISPLAY "GROUP MISPLACED"
           END-IF
           STOP RUN.
