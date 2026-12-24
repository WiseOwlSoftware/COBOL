      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-6
      *> rules: [2002-GR-14.8.33.3-6]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR6 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWFROM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "AAAAA" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F
           REWRITE R FROM "XY"
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "[" R "]"
           CLOSE F
           STOP RUN.
