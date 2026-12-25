      *>--- conformance-case
      *> id: SR-13_18_52_3-1
      *> rules: [SR-13.18.52.3-1, 2014-FMT-13.16.1,
      *>    2014-GR-13.18.52.3-1, 2014-SR-13.18.52.2-1,
      *>    GR-13.18.52.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.3 SR1 (SIGN clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 SIGN IS LEADING SEPARATE CHARACTER.
           05  A           PIC S9(3).
       01  G2.
           05  B           PIC S9(3)
                           SIGN IS TRAILING SEPARATE CHARACTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -12 TO A
           MOVE 45 TO B
           DISPLAY G1
           DISPLAY G2
           STOP RUN.
