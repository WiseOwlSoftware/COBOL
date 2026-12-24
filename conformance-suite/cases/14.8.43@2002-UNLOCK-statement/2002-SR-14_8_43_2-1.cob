      *>--- conformance-case
      *> id: 2002-SR-14_8_43_2-1
      *> rules: [2002-SR-14.8.43.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.43.2 SR1 (UNLOCK statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLK01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "UNLK01F"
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
           MOVE SPACES TO R1
           READ F1
           UNLOCK F1 RECORDS
           DISPLAY R1
           DISPLAY "UNLOCK DONE"
           CLOSE F1
           STOP RUN.
