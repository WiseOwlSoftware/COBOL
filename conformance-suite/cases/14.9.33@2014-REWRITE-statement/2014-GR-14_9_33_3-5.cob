      *>--- conformance-case
      *> id: 2014-GR-14_9_33_3-5
      *> rules: [2014-GR-14.9.33.3-5]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.3-29, 2014-A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.3 GR5 (REWRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWG5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rwg5a.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "rwg5b.dat" ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "NEWVL".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1 F2
           MOVE "OLD11" TO R1
           WRITE R1
           CLOSE F1 F2
           OPEN I-O F1
           OPEN OUTPUT F2
           READ F1 AT END CONTINUE END-READ
           REWRITE FILE F1 FROM W
           DISPLAY "R2=" R2
           CLOSE F1 F2
           STOP RUN.
