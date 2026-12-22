      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-1
      *> rules: [2014-SR-14.9.29.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.29.2 SR1 (READ statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1NAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sr1nat.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1 PIC X(4).
       01 R2 PIC N(2).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "ABCD" TO R1
           WRITE R1
           CLOSE F
           OPEN INPUT F
           READ F INTO W AT END CONTINUE END-READ
           DISPLAY "W=" W
           CLOSE F
           STOP RUN.
