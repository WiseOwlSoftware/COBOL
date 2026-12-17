      *>--- conformance-case
      *> id: 2002-GR-8_4_1_2_3-2
      *> rules: [2002-GR-8.4.1.2.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.3 GR2 (Subscripts). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS 3 TIMES.
       01 I PIC 9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO TBL
           DISPLAY ELEM (1)
           MOVE 3 TO I
           DISPLAY ELEM (I)
           DISPLAY ELEM (2)
           STOP RUN.
