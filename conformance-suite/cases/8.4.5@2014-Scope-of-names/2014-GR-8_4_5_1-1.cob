      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1-1
      *> rules: [2014-GR-8.4.5.1-1, GR-8.4.6.2.1-1, 2002-GR-8.4.5.1-1,
      *>    2002-GR-8.6.6-2, 2014-GR-8.6.6-2, GR-8.6.7-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.1 GR1: the names used are those of S11B and "all
      *> global names" of the elements that contain it. The X of S11P
      *> and the X of G2 are not global, so X is the one of G1 with and
      *> without the qualifier, and it is unique.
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
