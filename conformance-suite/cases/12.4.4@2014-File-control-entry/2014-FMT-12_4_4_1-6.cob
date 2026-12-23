      *>--- conformance-case
      *> id: 2014-FMT-12_4_4_1-6
      *> rules: [2014-FMT-12.4.4.1, 2014-FMT-12.4.4.8.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.1 (File control entry). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF031.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K1
               LOCK MODE IS MANUAL WITH LOCK RECORD.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
           05 K1 PIC X.
           05 A1 PIC XXX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
