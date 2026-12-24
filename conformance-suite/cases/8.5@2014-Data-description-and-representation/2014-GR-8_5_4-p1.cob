      *>--- conformance-case
      *> id: 2014-GR-8_5_4-p1
      *> rules: [2014-GR-8.5.4-p1, 2014-GR-8.5.4-7]
      *> accept: [2014]
      *> requires: [2014-A.4.3, 2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.4 p1 (Data description and representation). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Z1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       01 G2.
          05 D2 PIC X DYNAMIC LENGTH.
       01 G7.
          05 T1 PIC X OCCURS DYNAMIC CAPACITY IN C1.
          05 T2 PIC X OCCURS DYNAMIC CAPACITY IN C2.
       01 N PIC 9(3).
       01 X PIC X(2) VALUE "qq".
       PROCEDURE DIVISION.
       MAIN.
           IF D IS ALPHABETIC DISPLAY "D alpha" ELSE DISPLAY "D zl"
           END-IF
           DISPLAY "[" D D2 G7 "" "]"
           MOVE FUNCTION LENGTH(G2) TO N
           DISPLAY "G2 " N
           MOVE FUNCTION LENGTH(G7) TO N
           DISPLAY "G7 " N
           MOVE D TO X
           DISPLAY "[" X "]"
           STOP RUN.
