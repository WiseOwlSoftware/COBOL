      *>--- conformance-case
      *> id: 2002-SR-11_9_2-2
      *> rules: [2002-SR-11.9.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.9.2 SR2 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR2:
      *> "Literal-1 shall not be specified in a program that is
      *> contained within another program." The contained INNERPROG
      *> omits AS literal-1, but the test DISPLAYs unedited numeric
      *> items; by scripts/spec/place_witnesses.py (kb/Work PB4995).
      * Outer program, not contained: literal-1 is permitted here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPROG AS "OUTERPROG".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 5.
       01 WS-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "INNERPROG" USING WS-N
           MOVE WS-N TO WS-E
           DISPLAY "OUTER " WS-E
           STOP RUN.
      * Contained program: PROGRAM-ID without AS literal-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-E PIC Z9.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N
           MOVE LK-N TO IN-E
           DISPLAY "INNER " IN-E
           EXIT PROGRAM.
       END PROGRAM INNERPROG.
       END PROGRAM OUTERPROG.
