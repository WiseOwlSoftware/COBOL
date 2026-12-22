      *>--- conformance-case
      *> id: 2014-SR-8_4_5_2-2-2
      *> rules: [2014-SR-8.4.5.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.5.2 SR2 (Scope of names). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11O.

       PROCEDURE DIVISION.
           CALL "S11P" AS NESTED.

           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P IS COMMON RECURSIVE PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           ADD 1 TO N.
           MOVE N TO N-E.
           DISPLAY "N=" N-E.
           IF N < 2
               CALL "S11P" AS NESTED
           END-IF.
           EXIT PROGRAM.
       END PROGRAM S11P.
       END PROGRAM S11O.
