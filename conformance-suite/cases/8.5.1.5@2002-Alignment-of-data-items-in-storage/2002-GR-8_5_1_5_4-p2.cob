      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-p2
      *> rules: [2002-GR-8.5.1.5.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.4 p2 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does this rule require any observable
      *> outcome (output or acceptance) of a program, or does it
      *> describe only execution efficiency that no program output can
      *> witness? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A-BYTE PIC X.
          05 IDX PIC 9(4) USAGE BINARY SYNCHRONIZED.
          05 TOTAL PIC S9(8) USAGE BINARY SYNCHRONIZED.
       01 TBL.
          05 ELEM PIC 99 OCCURS 5 TIMES.
       01 DISP-TOTAL PIC 9(4).
       PROCEDURE DIVISION.
           MOVE "X" TO A-BYTE
           MOVE "1020304050" TO TBL
           MOVE 0 TO TOTAL
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 5
              ADD ELEM (IDX) TO TOTAL
           END-PERFORM
           MOVE TOTAL TO DISP-TOTAL
           DISPLAY DISP-TOTAL
           MOVE 3 TO IDX
           DISPLAY ELEM (IDX)
           DISPLAY A-BYTE
           STOP RUN.
