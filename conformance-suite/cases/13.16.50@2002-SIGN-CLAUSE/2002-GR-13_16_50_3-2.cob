      *>--- conformance-case
      *> id: 2002-GR-13_16_50_3-2
      *> rules: [2002-GR-13.16.50.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.50.3 GR2 (SIGN clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G SIGN IS LEADING SEPARATE CHARACTER.
          05 A PIC S9 VALUE -1.
          05 SUB SIGN IS TRAILING SEPARATE CHARACTER.
             10 B PIC S9 VALUE -2.
       PROCEDURE DIVISION.
           DISPLAY G.
           DISPLAY SUB.
           STOP RUN.
