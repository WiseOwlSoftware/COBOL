      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_1
      *> rules: [2002-FMT-12.3.4.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.1 (File control entry). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1858 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1.DAT"
               ACCESS MODE IS RANDOM
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
