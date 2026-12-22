      *>--- conformance-case
      *> id: GR-13_10_4-3
      *> rules: [GR-13.10.4-3, 2014-GR-13.10.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.10.4 GR3 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(7).
       01 C1 CONSTANT AS 2 + 3 * 4.
       01 C2 CONSTANT AS LENGTH OF WS-X.
       01 WS-T.
          05 WS-E PIC X OCCURS C1 TIMES.
       01 WS-N PIC 99.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE C1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE C2 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           COMPUTE WS-N = C1 + C2
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION LENGTH(WS-T) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
