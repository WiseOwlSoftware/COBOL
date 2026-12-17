      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-5
      *> rules: [2002-SR-8.4.1.1-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 SR5 (Uniqueness of reference). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 N PIC 9.
          05 T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       01 B.
          05 N PIC 9.
          05 T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE 2 TO N OF A
           MOVE 3 TO N OF B
           MOVE "a" TO T OF A (1)
           MOVE "b" TO T OF A (2)
           MOVE "x" TO T OF B (1)
           MOVE "y" TO T OF B (2)
           MOVE "z" TO T OF B (3)
           DISPLAY A
           DISPLAY B
           STOP RUN.
