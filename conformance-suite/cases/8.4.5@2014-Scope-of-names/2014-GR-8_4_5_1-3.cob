      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1-3
      *> rules: [2014-GR-8.4.5.1-3, GR-8.4.6.2.1-3, 2002-GR-8.4.5.1-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.1 GR3 b: S11B does not declare X, nor does S11A,
      *> which contains it; S11P, the next one, declares it, so the item
      *> is the one of S11P ("PARNT") and not the one of S11QP, which
      *> contains them all.
      *> §2014:8.4.5.1 GR3 (Scope of names). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11QP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X GLOBAL PIC X(5) VALUE "GRAND".
       PROCEDURE DIVISION.
           CALL "S11P".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X GLOBAL PIC X(5) VALUE "PARNT".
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
           EXIT PROGRAM.
       END PROGRAM S11B.
       END PROGRAM S11A.
       END PROGRAM S11P.
       END PROGRAM S11QP.
