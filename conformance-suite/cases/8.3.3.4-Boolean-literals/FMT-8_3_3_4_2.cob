      *>--- conformance-case
      *> id: FMT-8_3_3_4_2
      *> rules: [FMT-8.3.3.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.4.2 (Boolean literals). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B1 PIC 1(8) USAGE DISPLAY.
       01 WS-B2 PIC 1(8) USAGE DISPLAY.
       01 WS-B3 PIC 1(4) USAGE DISPLAY.
       01 WS-B4 PIC 1(8) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE B"10110011" TO WS-B1
           DISPLAY WS-B1
           MOVE BX"A5" TO WS-B2
           DISPLAY WS-B2
           MOVE B'0110' TO WS-B3
           DISPLAY WS-B3
           MOVE BX'3C' TO WS-B4
           DISPLAY WS-B4
           IF WS-B2 = B"10100101"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
