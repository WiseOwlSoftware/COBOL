      *>--- conformance-case
      *> id: 2014-SR-8_4_5_2-1-3
      *> rules: [2014-SR-8.4.5.2-1, 2014-GR-14.9.5.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.5.2 SR1 (Scope of names). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11O.
       PROCEDURE DIVISION.
           CALL "S11P".
           CALL "S11Q".
           CALL "S11P".
           CANCEL "S11P".
           CALL "S11P".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           ADD 1 TO N.
           MOVE N TO N-E.
           DISPLAY "N=" N-E.
           EXIT PROGRAM.
       END PROGRAM S11P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11Q.
       PROCEDURE DIVISION.
           CANCEL "S11P".
           EXIT PROGRAM.
       END PROGRAM S11Q.
       END PROGRAM S11O.
