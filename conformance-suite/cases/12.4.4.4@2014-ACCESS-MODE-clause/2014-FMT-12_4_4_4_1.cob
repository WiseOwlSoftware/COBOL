      *>--- conformance-case
      *> id: 2014-FMT-12_4_4_4_1
      *> rules: [2014-FMT-12.4.4.4.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.4.1 (ACCESS MODE clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat" ORGANIZATION INDEXED
           ACCESS MODE IS KEYED
           RECORD KEY K.
       
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R. 05 K PIC X(4).
           05 A PIC X(4).
       
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
