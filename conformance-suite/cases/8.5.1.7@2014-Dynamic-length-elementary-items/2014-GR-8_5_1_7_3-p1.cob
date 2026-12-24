      *>--- conformance-case
      *> id: 2014-GR-8_5_1_7_3-p1
      *> rules: [2014-GR-8.5.1.7.3-p1, 2014-GR-14.9.24.3-8]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.7.3 p1 (Dynamic-length elementary items). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 20.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCDE" TO D
           MOVE "xyz" TO D(2:2)
           MOVE FUNCTION LENGTH(D) TO N
           DISPLAY "[" D "]" N
           MOVE "Q" TO D(3:)
           MOVE FUNCTION LENGTH(D) TO N
           DISPLAY "[" D "]" N
           DISPLAY "[" D(2:) "]"
           STOP RUN.
