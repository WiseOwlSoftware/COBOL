      *>--- conformance-case
      *> id: SR-8_3_5-4
      *> rules: [SR-8.3.5-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.5 SR4 (Lexical elements). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-ELEM PIC 9(2) OCCURS 3 TIMES.
       01 WS-STR PIC X(6) VALUE "ABCDEF".
       01 WS-N PIC 9(3) VALUE 0.
       01 WS-I PIC 9 VALUE 2.
       01  WS-ELEM-E1 PIC Z9.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 10 TO WS-ELEM (1)
           MOVE 20 TO WS-ELEM (2)
           MOVE 30 TO WS-ELEM (3)
           MOVE WS-ELEM (WS-I) TO WS-ELEM-E1
           DISPLAY WS-ELEM-E1
           DISPLAY WS-STR (2:3)
           COMPUTE WS-N = (2 + 3) * 4
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           IF (WS-N = 20) AND (WS-I = 2)
               DISPLAY "COND OK"
           ELSE
               DISPLAY "COND BAD"
           END-IF
           DISPLAY FUNCTION UPPER-CASE ("abc")
           STOP RUN.
