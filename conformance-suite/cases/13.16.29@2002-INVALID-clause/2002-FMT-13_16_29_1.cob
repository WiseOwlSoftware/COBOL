      *>--- conformance-case
      *> id: 2002-FMT-13_16_29_1
      *> rules: [2002-FMT-13.16.29.1, 2014-FMT-13.18.31.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.29.1 (INVALID clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-AGE PIC 999 INVALID WHEN WS-AGE > 150.
       01  WS-NEXT PIC 999 VALUE 0.
       01  WS-AGE-E PIC ZZ9.
       01  WS-NEXT-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 42 TO WS-AGE
           ADD 1 TO WS-AGE GIVING WS-NEXT
           MOVE WS-AGE TO WS-AGE-E
           DISPLAY WS-AGE-E
           MOVE WS-NEXT TO WS-NEXT-E
           DISPLAY WS-NEXT-E
           IF WS-AGE > 150
               DISPLAY "OVER"
           ELSE
               DISPLAY "IN RANGE"
           END-IF
           STOP RUN.
