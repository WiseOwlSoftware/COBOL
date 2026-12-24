      *>--- conformance-case
      *> id: SR-13_18_57_3-1
      *> rules: [SR-13.18.57.3-1, 2014-SR-13.18.57.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR1 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPESAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BASE-ITEM       PIC X(3).
       01  REC-TYPE        TYPEDEF.
           05  F1          PIC X(2).
           05  F2          SAME AS BASE-ITEM.
       01  MY-REC          TYPE REC-TYPE.
       01  LEN-OUT         PIC 9(2).
       01  LEN-OUT-E PIC Z9.
       01  MY-REC-E PIC X(5).
       PROCEDURE DIVISION.
           MOVE "XY" TO F1 OF MY-REC
           MOVE "ABCDE" TO F2 OF MY-REC
           MOVE MY-REC TO MY-REC-E
           DISPLAY MY-REC-E
           MOVE FUNCTION LENGTH(MY-REC) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           MOVE FUNCTION LENGTH(F2 OF MY-REC) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           STOP RUN.
