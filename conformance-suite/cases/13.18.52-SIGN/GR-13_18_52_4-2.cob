      *>--- conformance-case
      *> id: GR-13_18_52_4-2
      *> rules: [GR-13.18.52.4-2, GR-13.3-p1, GR-13.11.1-p2,
      *>    2014-GR-13.18.52.3-2, 2014-GR-13.3-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.4 GR2 (SIGN clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 SIGN IS LEADING SEPARATE CHARACTER.
           05  A    PIC S9(3).
           05  G2 SIGN IS TRAILING SEPARATE CHARACTER.
               10  B    PIC S9(3).
               10  C    PIC S9(2).
       PROCEDURE DIVISION.
           MOVE -12 TO A
           MOVE -12 TO B
           MOVE 5 TO C
           DISPLAY G1
           DISPLAY G2
           STOP RUN.
