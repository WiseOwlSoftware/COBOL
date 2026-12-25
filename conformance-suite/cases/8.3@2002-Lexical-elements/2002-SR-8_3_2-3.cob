      *>--- conformance-case
      *> id: 2002-SR-8_3_2-3
      *> rules: [2002-SR-8.3.2-3, 2014-SR-8.3.2-3, SR-8.3.5-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.2 SR3 (Lexical elements). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEPPER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9V9 VALUE 0.
       01 WS-X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1.5 TO WS-N.
           IF WS-X = 2
               DISPLAY "IN-IF".
           DISPLAY "AFTER-PERIOD".
           IF WS-N = 1.5
               DISPLAY "N=1.5"
           ELSE
               DISPLAY "N-WRONG".
           STOP RUN.
