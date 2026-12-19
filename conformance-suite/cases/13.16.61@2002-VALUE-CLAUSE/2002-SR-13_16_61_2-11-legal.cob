      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-11-legal
      *> rules: [2002-SR-13.16.61.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR11 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G VALUE "ABCDEF".
           05  G1 PIC X(3).
           05  G2 PIC X(3).
       01  H VALUE ALL "*".
           05  H1 PIC X(2).
           05  H2 PIC X(2).
       01  K VALUE "12XY".
           05  K1 PIC 9(2).
           05  K2 PIC X(2).
       01  K1-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G1
           DISPLAY G2
           DISPLAY H
           DISPLAY H2
           MOVE K1 TO K1-E
           DISPLAY K1-E
           DISPLAY K2
           STOP RUN.
