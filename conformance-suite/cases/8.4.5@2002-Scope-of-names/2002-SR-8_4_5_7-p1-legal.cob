      *>--- conformance-case
      *> id: 2002-SR-8_4_5_7-p1-legal
      *> rules: [2002-SR-8.4.5.7-p1, 2014-SR-8.4.5.7-p1,
      *>    SR-8.4.6.8-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.7 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER IS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0 GLOBAL.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "OUTER " CNT-E
           IF CNT < 2
               CALL "INNER"
           END-IF
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           MOVE CNT TO CNT-E
           DISPLAY "INNER " CNT-E
           CALL OUTER
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
