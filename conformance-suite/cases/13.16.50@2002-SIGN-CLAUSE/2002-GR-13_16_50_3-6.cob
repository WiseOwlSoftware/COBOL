      *>--- conformance-case
      *> id: 2002-GR-13_16_50_3-6
      *> rules: [2002-GR-13.16.50.3-6, 2014-GR-13.18.52.3-1,
      *>    2014-GR-13.18.52.3-6, 2002-GR-13.16.50.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.50.3 GR6 (SIGN clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNSEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-GRP.
          05 A-NUM PIC S999 SIGN LEADING SEPARATE CHARACTER.
       01 B-GRP.
          05 B-NUM PIC S999 SIGN TRAILING SEPARATE CHARACTER.
       PROCEDURE DIVISION.
           MOVE -123 TO A-NUM
           MOVE 45 TO B-NUM
           DISPLAY A-GRP
           DISPLAY B-GRP
           MOVE 7 TO A-NUM
           MOVE -8 TO B-NUM
           DISPLAY A-GRP
           DISPLAY B-GRP
           STOP RUN.
