      *>--- conformance-case
      *> id: SR-14_9_30_3-4
      *> rules: [SR-14.9.30.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.30.3 SR4 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKRD.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO R1
           WRITE R1
           MOVE "BRAVO" TO R1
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
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY R1
           END-READ
           CLOSE F1
           STOP RUN.
