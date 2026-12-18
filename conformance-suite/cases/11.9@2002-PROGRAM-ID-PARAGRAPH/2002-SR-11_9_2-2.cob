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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * Outer program, not contained: literal-1 is permitted here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPROG AS "OUTERPROG".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
           CALL "INNERPROG" USING WS-N
           DISPLAY "OUTER " WS-N
           STOP RUN.
      * Contained program: PROGRAM-ID without AS literal-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N
           DISPLAY "INNER " LK-N
           EXIT PROGRAM.
       END PROGRAM INNERPROG.
       END PROGRAM OUTERPROG.
