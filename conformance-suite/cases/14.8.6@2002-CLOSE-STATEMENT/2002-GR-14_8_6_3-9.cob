      *>--- conformance-case
      *> id: 2002-GR-14_8_6_3-9
      *> rules: [2002-GR-14.8.6.3-9, 2014-GR-14.9.6.3-9]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:14.8.6.3 GR9 (CLOSE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSELK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "CLOSELK.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-S1.
           SELECT F2 ASSIGN TO "CLOSELK.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-S2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-S1 PIC XX.
       01 WS-S2 PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SHARING WITH NO OTHER F1
           MOVE "HELLO" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT SHARING WITH NO OTHER F2
           DISPLAY WS-S2
           READ F2
           DISPLAY R2
           CLOSE F2
           STOP RUN.
