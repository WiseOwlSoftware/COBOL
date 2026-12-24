      *>--- conformance-case
      *> id: 2002-GR-14_8_6_3-3
      *> rules: [2002-GR-14.8.6.3-3, 2014-GR-14.9.6.3-3]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-14, 2014-A.3-24]
      *> source-format: fixed
      *>---
      *> §2002:14.8.6.3 GR3 (CLOSE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "CLSNR.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "ABCDE" TO R
           WRITE R
           CLOSE F WITH NO REWIND
           MOVE SPACES TO R
           OPEN INPUT F
           READ F
           DISPLAY R
           CLOSE F
           STOP RUN.
