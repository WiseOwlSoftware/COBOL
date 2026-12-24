      *>--- conformance-case
      *> id: 2002-GR-9_1_7_1-p2
      *> rules: [2002-GR-9.1.7.1-p2, 2014-GR-9.1.7.1-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:9.1.7.1 p2 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SEQRW.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "AAAAA" TO R
           WRITE R
           MOVE "BBBBB" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F
           MOVE "XXXXX" TO R
           REWRITE R
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY R
           READ F
           DISPLAY R
           CLOSE F
           STOP RUN.
