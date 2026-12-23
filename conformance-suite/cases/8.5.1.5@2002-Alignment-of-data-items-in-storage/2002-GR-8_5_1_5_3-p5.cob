      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p5
      *> rules: [2002-GR-8.5.1.5.3-p5, 2014-GR-8.5.1.5.3-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.3 p5 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 X PIC 1 USAGE BIT VALUE B"0".
          05 G.
             10 B1 PIC 1(3) USAGE BIT VALUE B"101".
             10 B1X PIC 1(4) USAGE BIT VALUE B"0000".
          05 G2 REDEFINES G PIC 1(7) USAGE BIT.
       PROCEDURE DIVISION.
           IF G2 = B"1010000"
               DISPLAY "ALIGNED"
           ELSE
               DISPLAY "MISALIGNED"
           END-IF
           STOP RUN.
