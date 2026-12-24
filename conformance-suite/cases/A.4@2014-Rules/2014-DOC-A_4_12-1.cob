      *>--- conformance-case
      *> id: 2014-DOC-A_4_12-1
      *> rules: [2014-DOC-A.4.12-1]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.3-29, 2014-A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.4.12 item 1 (?). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r3 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "rwrel.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 RR PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9 VALUE 0.
       01 W4 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT R
           MOVE 1 TO RK
           WRITE FILE R FROM "AAAA"
           MOVE 2 TO RK
           WRITE FILE R FROM "BBBB"
           CLOSE R
           OPEN I-O R
           MOVE 2 TO RK
           REWRITE FILE R FROM W4
           MOVE 1 TO RK
           READ R
           DISPLAY "[" RR "]"
           MOVE 2 TO RK
           READ R
           DISPLAY "[" RR "]"
           CLOSE R
           STOP RUN.
