      *>--- conformance-case
      *> id: SR-14_9_2_3-6
      *> rules: [SR-14.9.2.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.2.3 SR6 (ADD statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 F-X PIC 99 VALUE 5.
          05 F-Y PIC 99 VALUE 7.
          05 F-Z PIC 99 VALUE 1.
       01 GRP-B.
          05 F-X PIC 99 VALUE 10.
          05 F-Y PIC 99 VALUE 20.
          05 F-W PIC 99 VALUE 30.
       01  F-X-E1 PIC Z9.
       01  F-Y-E1 PIC Z9.
       01  F-W-E1 PIC Z9.
       01  F-Z-E1 PIC Z9.
       PROCEDURE DIVISION.
           ADD CORRESPONDING GRP-A TO GRP-B
           MOVE F-X OF GRP-B TO F-X-E1
           DISPLAY F-X-E1
           MOVE F-Y OF GRP-B TO F-Y-E1
           DISPLAY F-Y-E1
           MOVE F-W OF GRP-B TO F-W-E1
           DISPLAY F-W-E1
           MOVE F-Z OF GRP-A TO F-Z-E1
           DISPLAY F-Z-E1
           STOP RUN.
