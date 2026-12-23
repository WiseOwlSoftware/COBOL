      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-6
      *> rules: [2002-SR-14.8.33.2-6, 2014-SR-14.9.33.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.2 SR6 (REWRITE statement). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWTESTF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "AAAAAAAAAA" TO REC
           WRITE REC
           CLOSE F
           OPEN I-O F
           READ F
           REWRITE REC FROM 1.5
           CLOSE F
           STOP RUN.
