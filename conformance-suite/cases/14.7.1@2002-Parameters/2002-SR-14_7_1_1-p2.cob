      *>--- conformance-case
      *> id: 2002-SR-14_7_1_1-p2
      *> rules: [2002-SR-14.7.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.1 p2 (Parameters). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 14.7.1.1 p2: "If either the formal parameter or the
      *> corresponding argument is a strongly-typed group item, both
      *> shall be of the same type."; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT-TYPE TYPEDEF STRONG GLOBAL.
          05 PT-X PIC 9(3).
          05 PT-Y PIC 9(3).
       01 MY-PT TYPE PT-TYPE.
       01 OUT-X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE 3 TO PT-X OF MY-PT
           MOVE 4 TO PT-Y OF MY-PT
           CALL "SWAPPT" USING BY CONTENT MY-PT
           MOVE PT-X OF MY-PT TO OUT-X
           DISPLAY OUT-X
           MOVE PT-Y OF MY-PT TO OUT-X
           DISPLAY OUT-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWAPPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TMP PIC 9(3) VALUE 0.
       01 OUT-Y PIC X(3) VALUE SPACES.
       LINKAGE SECTION.
       01 LP TYPE PT-TYPE.
       PROCEDURE DIVISION USING LP.
           MOVE PT-X OF LP TO TMP
           MOVE PT-Y OF LP TO PT-X OF LP
           MOVE TMP TO PT-Y OF LP
           MOVE PT-X OF LP TO OUT-Y
           DISPLAY OUT-Y
           MOVE PT-Y OF LP TO OUT-Y
           DISPLAY OUT-Y
           EXIT PROGRAM.
       END PROGRAM SWAPPT.
       END PROGRAM MAINPROG.
