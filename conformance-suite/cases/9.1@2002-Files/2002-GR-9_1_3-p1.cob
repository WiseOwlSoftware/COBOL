      *>--- conformance-case
      *> id: 2002-GR-9_1_3-p1
      *> rules: [2002-GR-9.1.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.3 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCONN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FCONNA"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "FCONNB"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2
           MOVE "ABCDE" TO R2
           WRITE R2
           CLOSE F1 F2
           OPEN INPUT F1 F2
           READ F2
               AT END DISPLAY "EOF2"
           END-READ
           READ F1
               AT END DISPLAY "EOF1"
           END-READ
           DISPLAY S1
           DISPLAY S2
           DISPLAY R2
           CLOSE F1 F2
           STOP RUN.
