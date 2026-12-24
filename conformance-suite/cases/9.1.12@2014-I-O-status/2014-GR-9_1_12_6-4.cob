      *>--- conformance-case
      *> id: 2014-GR-9_1_12_6-4
      *> rules: [2014-GR-9.1.12.6-4, 2014-GR-13.18.43.3-19]
      *> accept: [2014]
      *> portable: unverified
      *> requires: [2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2014:9.1.12.6 GR4 (I-O status). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW44C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "rw44c.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FR RECORD CONTAINS 3 TO 5 CHARACTERS.
       01  R2 PIC X(2).
       01  R3 PIC X(3).
       01  R5 PIC X(5).
       01  R6 PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FR.
           MOVE 1 TO RK.
           MOVE "AAA" TO R3.
           WRITE R3.
           DISPLAY "WRITE 3 " ST.
           CLOSE FR.
           OPEN I-O FR.
           MOVE "BB" TO R2.
           REWRITE R2.
           DISPLAY "REWRITE 2 " ST.
           MOVE "CCCCCC" TO R6.
           REWRITE R6.
           DISPLAY "REWRITE 6 " ST.
           READ FR.
           DISPLAY "READ " ST " " R3.
           MOVE "DDDDD" TO R5.
           REWRITE R5.
           DISPLAY "REWRITE 5 " ST.
           READ FR.
           DISPLAY "READ " ST " " R5.
           CLOSE FR.
           STOP RUN.
