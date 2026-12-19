      *>--- conformance-case
      *> id: 2002-GR-8_6_6-2
      *> rules: [2002-GR-8.6.6-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.6 GR2 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-VAL PIC X(5) GLOBAL VALUE "HELLO".
       01 G-NUM PIC 9(3) GLOBAL VALUE 100.
       01  G-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "MIDDLE"
           DISPLAY G-VAL
           MOVE G-NUM TO G-NUM-E
           DISPLAY G-NUM-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDDLE.
       PROCEDURE DIVISION.
           DISPLAY G-VAL
           ADD 1 TO G-NUM
           CALL "INNER"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE G-NUM TO G-NUM-E
           DISPLAY G-NUM-E
           MOVE "WORLD" TO G-VAL
           ADD 10 TO G-NUM
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM MIDDLE.
       END PROGRAM OUTER.
