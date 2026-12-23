      *>--- conformance-case
      *> id: 2014-FMT-13_18_13_1
      *> rules: [2014-FMT-13.18.13.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.13.1 (CODE-SET clause). A refusal: the rule forbids
      *> line 16 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1970 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.13.1: the alphabet list and the FOR phrases are
      *> alternatives.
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
           CODE-SET IS AL1 FOR NATIONAL IS AL2.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
