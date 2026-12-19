      *>--- conformance-case
      *> id: SR-14_9_35_3-6
      *> rules: [SR-14.9.35.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.3 SR6 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWFROM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01 W1 PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "1111111111" TO R1
           WRITE R1
           MOVE "2222222222" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           READ F1
           REWRITE R1 FROM W1
           READ F1
           REWRITE R1 FROM "XY"
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "[" R1 "]"
           READ F1
           DISPLAY "[" R1 "]"
           CLOSE F1
           STOP RUN.
