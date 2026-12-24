      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_9-p1
      *> rules: [2002-GR-8.8.4.1.1.9-p1, 2014-GR-8.8.4.1.1.9-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The program collating sequence is STANDARD-1, so the order of the
      *> characters is not the implementor's.
      *> §2002:8.8.4.1.1.9 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STGRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF STRONG.
          05 N1 PIC S9(3) SIGN LEADING SEPARATE.
          05 N2 PIC X(2).
       01 A TYPE PAIR-T.
       01 B TYPE PAIR-T.
       PROCEDURE DIVISION.
           MOVE -5 TO N1 OF A
           MOVE "AB" TO N2 OF A
           MOVE 3 TO N1 OF B
           MOVE "AB" TO N2 OF B
           IF A < B
              DISPLAY "LESS"
           ELSE
              DISPLAY "NOT LESS"
           END-IF
           MOVE 3 TO N1 OF A
           MOVE "AC" TO N2 OF B
           IF A < B
              DISPLAY "LESS2"
           ELSE
              DISPLAY "NOT LESS2"
           END-IF
           STOP RUN.
