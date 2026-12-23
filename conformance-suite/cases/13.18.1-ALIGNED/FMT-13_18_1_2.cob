      *>--- conformance-case
      *> id: FMT-13_18_1_2
      *> rules: [FMT-13.18.1.2, 2014-FMT-13.16.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.1.2 (ALIGNED clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  B1      PIC 1      USAGE BIT VALUE B"1".
           05  B2      PIC 1(3)   USAGE BIT ALIGNED VALUE B"101".
           05  B3      PIC 1(2)   USAGE BIT ALIGNED VALUE B"01".
       01  D3          PIC 1(3)   USAGE DISPLAY.
       01  D2          PIC 1(2)   USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE B2 TO D3
           DISPLAY D3
           MOVE B3 TO D2
           DISPLAY D2
           IF B2 = B"101"
               DISPLAY "B2 OK"
           ELSE
               DISPLAY "B2 BAD"
           END-IF
           MOVE B"010" TO B2
           MOVE B2 TO D3
           DISPLAY D3
           IF B1 = B"1"
               DISPLAY "B1 OK"
           ELSE
               DISPLAY "B1 BAD"
           END-IF
           STOP RUN.
