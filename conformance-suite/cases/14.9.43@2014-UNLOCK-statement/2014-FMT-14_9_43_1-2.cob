      *>--- conformance-case
      *> id: 2014-FMT-14_9_43_1-2
      *> rules: [2014-FMT-14.9.43.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.43.1 (UNLOCK statement). A refusal: the rule forbids
      *> line 19 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLRR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s101-f1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "s101-f2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           UNLOCK F1 RECORD RECORDS.
           CLOSE F1 F2.
           DISPLAY "OK".
           STOP RUN.
