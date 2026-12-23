      *>--- conformance-case
      *> id: 2014-SR-14_9_47_2-9-2
      *> rules: [2014-SR-14.9.47.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.2 SR9 (WRITE statement). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7353 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFBEXP.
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
       01  N PIC 9 VALUE 1.
       01  TBL.
           05  E PIC 1(8) USAGE BIT OCCURS 3.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F
           WRITE FILE F FROM E (2 ** 1)
           CLOSE F
           STOP RUN.
