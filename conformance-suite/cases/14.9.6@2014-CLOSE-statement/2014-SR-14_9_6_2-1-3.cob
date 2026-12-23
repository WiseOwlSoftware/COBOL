      *>--- conformance-case
      *> id: 2014-SR-14_9_6_2-1-3
      *> rules: [2014-SR-14.9.6.2-1, 2014-GR-9.1.9-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.6.2 SR1 (CLOSE statement). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1693 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCUN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rcun.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F REEL
           DISPLAY "DONE"
           STOP RUN.
