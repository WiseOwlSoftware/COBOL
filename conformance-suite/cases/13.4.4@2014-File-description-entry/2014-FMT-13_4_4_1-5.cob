      *>--- conformance-case
      *> id: 2014-FMT-13_4_4_1-5
      *> rules: [2014-FMT-13.4.4.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.1 (File description entry). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2604 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF045.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-A IS NATIVE
           ALPHABET AL-N FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD F1 RECORD CONTAINS 4 CHARACTERS
           CODE-SET IS AL-A.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
