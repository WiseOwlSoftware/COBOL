      *>--- conformance-case
      *> id: 2014-GR-9_1_13-2
      *> rules: [2014-GR-9.1.13-2, 2002-GR-9.1.13-2, GR-9.1.14-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.1.13 GR2 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r8 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S16IK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "s16ik2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RELF.
       D1-P.
           DISPLAY "USE " ST.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RELF.
           MOVE 1 TO RK.
           MOVE "AAAA" TO R.
           WRITE R.
           WRITE R
               INVALID KEY
                   PERFORM SHOW-IT
                   DISPLAY "BACK " ST
               NOT INVALID KEY DISPLAY "NOT-1"
           END-WRITE.
           DISPLAY "AFTER-1".
           WRITE R
               INVALID KEY
                   DISPLAY "IN " ST
                   GO TO M2
               NOT INVALID KEY DISPLAY "NOT-2"
           END-WRITE.
           DISPLAY "FELL-THROUGH".
       M2.
           DISPLAY "AT-M2".
           CLOSE RELF.
           STOP RUN.
       SHOW-IT.
           DISPLAY "PERFORMED".
