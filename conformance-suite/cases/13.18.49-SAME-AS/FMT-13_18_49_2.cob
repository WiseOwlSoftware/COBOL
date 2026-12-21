      *>--- conformance-case
      *> id: FMT-13_18_49_2
      *> rules: [FMT-13.18.49.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.2 (SAME AS clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A.
          05 WS-X PIC X(3).
          05 WS-N PIC 9(2).
       01 WS-B SAME AS WS-A.
       01 WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO WS-X OF WS-A
           MOVE 42 TO WS-N OF WS-A
           MOVE "XYZ" TO WS-X OF WS-B
           MOVE 7 TO WS-N OF WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           MOVE FUNCTION LENGTH(WS-B) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
