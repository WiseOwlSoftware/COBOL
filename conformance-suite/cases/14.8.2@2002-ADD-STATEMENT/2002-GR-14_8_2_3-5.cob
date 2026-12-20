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
       01  F1-E1 PIC Z9.
       01  F3-E1 PIC Z9.
       01  F4-E1 PIC Z9.
       01  F2-E1 PIC Z9.
       PROCEDURE DIVISION.
           ADD CORRESPONDING GRP-A TO GRP-B.
           MOVE F1 OF GRP-B TO F1-E1
           DISPLAY F1-E1.
           MOVE F3 OF GRP-B TO F3-E1
           DISPLAY F3-E1.
           MOVE F4 OF GRP-B TO F4-E1
           DISPLAY F4-E1.
           MOVE F2 OF GRP-A TO F2-E1
           DISPLAY F2-E1.
           STOP RUN.
