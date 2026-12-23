      *>--- conformance-case
      *> id: 2014-FMT-14_9_45_1-2
      *> rules: [2014-FMT-14.9.45.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.45.1 (USE statement). A refusal: the rule forbids
      *> line 15 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEEE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s101-u1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD EXCEPTION ERROR
               PROCEDURE ON F1.
       D-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
