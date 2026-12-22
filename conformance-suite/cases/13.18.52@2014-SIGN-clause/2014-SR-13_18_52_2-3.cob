      *>--- conformance-case
      *> id: 2014-SR-13_18_52_2-3
      *> rules: [2014-SR-13.18.52.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.52.2 SR3 (SIGN clause). A refusal: the rule forbids
      *> line 14 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1672 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D52CSN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d52csn.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  R.
           05  N PIC S9(4) SIGN IS LEADING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
