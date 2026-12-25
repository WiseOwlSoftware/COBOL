      *>--- conformance-case
      *> id: SR-13_18_52_3-2
      *> rules: [SR-13.18.52.3-2, 2014-SR-13.18.52.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> N3: the entry may be of usage national too; its sign is then the
      *> national character - before the digits.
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
          01 N3 PIC S9(3) USAGE NATIONAL SIGN LEADING SEPARATE.
          01 N4 REDEFINES N3 PIC N(4).
       PROCEDURE DIVISION.
           MOVE -12 TO N1
           MOVE 45 TO N2
           DISPLAY G1
           DISPLAY G2
           ADD N1 TO N2
           DISPLAY G2
           MOVE N1 TO N3
           IF N4 = N"-012" DISPLAY "NATIONAL"
           ELSE DISPLAY "WRONG: NATIONAL" END-IF
           STOP RUN.
