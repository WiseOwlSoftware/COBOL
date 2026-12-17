      *>--- conformance-case
      *> id: 2002-FMT-8_4_3_1
      *> rules: [2002-FMT-8.4.3.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.3.1 (Condition-name). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ELEM PIC X OCCURS 3 TIMES.
             88 FLAG-A VALUE "A".
       PROCEDURE DIVISION.
           MOVE "B" TO ELEM (1).
           MOVE "A" TO ELEM (2).
           MOVE "C" TO ELEM (3).
           IF FLAG-A OF GRP (2)
               DISPLAY "YES"
           END-IF.
           IF FLAG-A IN ELEM OF GRP (1)
               DISPLAY "WRONG"
           ELSE
               DISPLAY "NOT A"
           END-IF.
           IF FLAG-A (3)
               DISPLAY "WRONG"
           ELSE
               DISPLAY "NOT A"
           END-IF.
           STOP RUN.
