      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_1-p1
      *> rules: [2002-GR-8.5.1.5.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.1 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1 PIC X VALUE "X".
          05 G2 PIC 9(3) VALUE 123.
          05 G3 PIC XX VALUE "YZ".
       01 H REDEFINES G.
          05 H1 PIC XX.
          05 H2 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY H1.
           DISPLAY H2.
           DISPLAY G.
           STOP RUN.
