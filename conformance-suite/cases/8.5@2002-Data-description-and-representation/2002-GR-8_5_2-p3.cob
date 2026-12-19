      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p3
      *> rules: [2002-GR-8.5.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 p3 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPDISP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(3).
          05 N PIC 9(4) COMP.
       01 CNT PIC 9(2).
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "AAA" TO A
           MOVE 0 TO N
           MOVE 0 TO CNT
           INSPECT G TALLYING CNT FOR ALL "A"
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           STOP RUN.
