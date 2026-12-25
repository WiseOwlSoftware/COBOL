      *>--- conformance-case
      *> id: 2014-GR-8_5_1_9_2-p1
      *> rules: [2014-GR-8.5.1.9.2-p1, 2014-GR-8.5.1.9-p3,
      *>    GR-8.5.1.12.3-p1, GR-8.5.1.12.1-p3]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.3 p1: D and E match with their unlike LIMIT
      *> phrases, and each counts as zero length, so the tables T and U
      *> stand at the same relative byte position 3 and the MOVE is
      *> allowed. E takes the first five characters, its limit.
      *> §2014:8.5.1.9.2 p1; §2014:8.5.1.9 p3 (Variable-length groups).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC X(3) VALUE "abc".
          05 AR REDEFINES A.
             10 AR1 PIC X OCCURS 3.
          05 D PIC X DYNAMIC LENGTH LIMIT 20.
          05 T PIC X(2) OCCURS DYNAMIC CAPACITY IN TC.
          05 Z PIC X VALUE "z".
       01 G2.
          05 B PIC X(3).
          05 E PIC X DYNAMIC LENGTH LIMIT 5.
          05 U PIC X(2) OCCURS DYNAMIC CAPACITY IN UC.
          05 Y PIC X.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "longish value" TO D
           MOVE "t1" TO T(1) MOVE "t2" TO T(2)
           MOVE G1 TO G2
           MOVE UC TO N
           MOVE N TO N-E
           DISPLAY "[" B "][" E "][" N-E "][" U(1) U(2) "][" Y "]"
           STOP RUN.
