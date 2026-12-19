      *>--- conformance-case
      *> id: SR-13_18_52_3-2
      *> rules: [SR-13.18.52.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.52.3 SR2 (SIGN clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 N1 PIC S9(3) USAGE DISPLAY SIGN LEADING SEPARATE.
       01 G2.
          05 N2 PIC S9(3) USAGE DISPLAY
                SIGN TRAILING SEPARATE CHARACTER.
       PROCEDURE DIVISION.
           MOVE -12 TO N1
           MOVE 45 TO N2
           DISPLAY G1
           DISPLAY G2
           ADD N1 TO N2
           DISPLAY G2
           STOP RUN.
