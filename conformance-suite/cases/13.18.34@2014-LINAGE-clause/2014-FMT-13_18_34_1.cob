      *>--- conformance-case
      *> id: 2014-FMT-13_18_34_1
      *> rules: [2014-FMT-13.18.34.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.34.1 (LINAGE clause). A refusal: the rule forbids
      *> line 15 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1970 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.34.1: each LINAGE phrase is written once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS NATIVE
           ALPHABET AL2 FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F
           LINAGE 10 TOP 1 TOP 1.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
