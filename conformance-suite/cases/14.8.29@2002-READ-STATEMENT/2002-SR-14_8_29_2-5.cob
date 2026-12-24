      *>--- conformance-case
      *> id: 2002-SR-14_8_29_2-5
      *> rules: [2002-SR-14.8.29.2-5]
      *> accept: [2002]
      *> requires: [2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR5 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKF"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY R1
           END-READ
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY R1
           END-READ
           CLOSE F1
           STOP RUN.
