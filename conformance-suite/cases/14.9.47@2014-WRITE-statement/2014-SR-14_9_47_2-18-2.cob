      *>--- conformance-case
      *> id: 2014-SR-14_9_47_2-18-2
      *> rules: [2014-SR-14.9.47.2-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.2 SR18 (WRITE statement). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0860 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WNOTEOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d066sq.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(10).
       WORKING-STORAGE SECTION.
       01  NW PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F
           WRITE R FROM NW AFTER ADVANCING 1 LINE
               NOT AT END-OF-PAGE DISPLAY "N"
           END-WRITE
           CLOSE F
           STOP RUN.
