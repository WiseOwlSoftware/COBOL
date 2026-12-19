      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-1
      *> rules: [2002-SR-8.4.5.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.2 SR1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNER" USING WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9.
       PROCEDURE DIVISION USING LK-N.
           DISPLAY "INNER CALLED"
           ADD 1 TO LK-N
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
