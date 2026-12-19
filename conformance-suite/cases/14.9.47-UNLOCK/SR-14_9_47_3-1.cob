      *>--- conformance-case
      *> id: SR-14_9_47_3-1
      *> rules: [SR-14.9.47.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.47.3 SR1 (UNLOCK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "UNLKF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           READ F1
           UNLOCK F1 RECORDS
           DISPLAY R1
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
