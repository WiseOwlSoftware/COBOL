      *>--- conformance-case
      *> id: 2002-SR-8_4_5_7-p1-legal
      *> rules: [2002-SR-8.4.5.7-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           DISPLAY "OUTER " CNT
           IF CNT < 2
               CALL "INNER"
           END-IF
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY "INNER " CNT
           CALL OUTER
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
