      *>--- conformance-case
      *> id: 2002-GR-14_8_2_3-3
      *> rules: [2002-GR-14.8.2.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.3 GR3 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 A PIC 99 VALUE 12.
          05 B PIC 99 VALUE 30.
          05 C PIC 99 VALUE 5.
       01 DST.
          05 A PIC 99 VALUE 10.
          05 B PIC 99 VALUE 7.
          05 D PIC 99 VALUE 1.
       PROCEDURE DIVISION.
           ADD CORRESPONDING SRC TO DST.
           DISPLAY A OF DST.
           DISPLAY B OF DST.
           DISPLAY D OF DST.
           DISPLAY C OF SRC.
           STOP RUN.
