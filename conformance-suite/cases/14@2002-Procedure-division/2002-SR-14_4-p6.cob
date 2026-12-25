      *>--- conformance-case
      *> id: 2002-SR-14_4-p6
      *> rules: [2002-SR-14.4-p6, SR-14.5.1-p6, 2014-SR-14.5-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.4 p6 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENT01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 0.
       01  WS-X-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-X ADD 1 TO WS-X
           MOVE WS-X TO WS-X-E
           DISPLAY WS-X-E.
           IF WS-X = 5
               DISPLAY "A"
               DISPLAY "B".
           DISPLAY "C"
           STOP RUN.
