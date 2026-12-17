      *>--- conformance-case
      *> id: 2002-GR-14_8_2_3-5
      *> rules: [2002-GR-14.8.2.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.3 GR5 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 F1 PIC 99 VALUE 10.
          05 F2 PIC 99 VALUE 20.
          05 F3 PIC 99 VALUE 30.
       01 GRP-B.
          05 F1 PIC 99 VALUE 1.
          05 F3 PIC 99 VALUE 3.
          05 F4 PIC 99 VALUE 4.
       PROCEDURE DIVISION.
           ADD CORRESPONDING GRP-A TO GRP-B.
           DISPLAY F1 OF GRP-B.
           DISPLAY F3 OF GRP-B.
           DISPLAY F4 OF GRP-B.
           DISPLAY F2 OF GRP-A.
           STOP RUN.
