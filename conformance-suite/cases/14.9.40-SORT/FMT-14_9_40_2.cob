      *>--- conformance-case
      *> id: FMT-14_9_40_2
      *> rules: [FMT-14.9.40.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.2 (SORT statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTTBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 4 TIMES.
             10 K PIC 9.
             10 V PIC X.
       PROCEDURE DIVISION.
           MOVE "3C1A4D2B" TO T
           SORT E ON DESCENDING KEY K
           DISPLAY T
           MOVE "2X1A2Y1B" TO T
           SORT E ON ASCENDING KEY K WITH DUPLICATES IN ORDER
           DISPLAY T
           STOP RUN.
