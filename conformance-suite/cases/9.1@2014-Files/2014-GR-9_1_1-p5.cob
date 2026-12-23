      *>--- conformance-case
      *> id: 2014-GR-9_1_1-p5
      *> rules: [2014-GR-9.1.1-p5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.1.1 p5 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r30 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPANBLK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "spanblk.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 BLOCK CONTAINS 10 CHARACTERS.
       01  R1 PIC X(26).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJKLMNOPQRSTUVWXYZ" TO R1
           WRITE R1
           MOVE "0123456789012345678901234Z" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY R1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY R1
           CLOSE F1
           STOP RUN.
