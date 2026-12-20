      *>--- conformance-case
      *> id: SR-14_9_35_3-8
      *> rules: [SR-14.9.35.3-8]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.3 SR8 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFUNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWFUNC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-SRC PIC X(10) VALUE "abcdefghij".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "hello-1234" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           READ F1
               AT END DISPLAY "EOF1"
           END-READ
           REWRITE FILE F1 FROM FUNCTION UPPER-CASE (WS-SRC)
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY R1
           CLOSE F1
           STOP RUN.
