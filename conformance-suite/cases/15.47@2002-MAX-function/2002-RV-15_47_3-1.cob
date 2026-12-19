      *>--- conformance-case
      *> id: 2002-RV-15_47_3-1
      *> rules: [2002-RV-15.47.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47.3 RV1 (MAX function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-INT     PIC 99.
       01  W-ONE     PIC 9.
       01  W-DEC     PIC -9.99.
       01  A         PIC S99 VALUE -40.
       01  B         PIC S99 VALUE 12.
       01  C         PIC S99 VALUE 9.
       01  W-ONE-E PIC X.
       01  W-INT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MAX(3 7 5) TO W-ONE
           MOVE W-ONE TO W-ONE-E
           DISPLAY W-ONE-E
           MOVE FUNCTION MAX(9 10) TO W-INT
           MOVE W-INT TO W-INT-E
           DISPLAY W-INT-E
           MOVE FUNCTION MAX(-2.5 1.25 -10) TO W-DEC
           DISPLAY W-DEC
           MOVE FUNCTION MAX(A B C) TO W-INT
           MOVE W-INT TO W-INT-E
           DISPLAY W-INT-E
           STOP RUN.
