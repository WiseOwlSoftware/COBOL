      *>--- conformance-case
      *> id: 2014-SR-13_18_49_2-7
      *> rules: [2014-SR-13.18.49.2-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.49.2 SR7 (SAME AS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R38LK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "R38LKI" USING W.
           DISPLAY "[" W "]".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R38LKI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-REC.
          05 KA PIC X(3).
          05 KB PIC X(2).
       01 LK-COPY SAME AS LK-REC.
       PROCEDURE DIVISION USING LK-COPY.
       B-PARA.
           DISPLAY "[" KA OF LK-COPY "][" KB OF LK-COPY "]".
           MOVE "yz" TO KB OF LK-COPY.
           EXIT PROGRAM.
       END PROGRAM R38LKI.
       END PROGRAM R38LK.
