      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1-1
      *> rules: [2014-GR-8.4.5.1-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.5.1 GR1 (Scope of names). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  X PIC X(5) VALUE "TOPMO".
       01  G2.
           05  X PIC X(5) VALUE "LOCAL".
       PROCEDURE DIVISION.
           CALL "S11P".

           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(5) VALUE "PARNT".
       PROCEDURE DIVISION.
           CALL "S11A".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11A.
       PROCEDURE DIVISION.
           CALL "S11B".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11B.
       PROCEDURE DIVISION.
           DISPLAY X.
           DISPLAY X OF G1.
           EXIT PROGRAM.
       END PROGRAM S11B.
       END PROGRAM S11A.
       END PROGRAM S11P.
       END PROGRAM S11O.
