      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-4
      *> rules: [2002-SR-12.3.4.6.2-4, 2014-SR-12.4.4.6.2-4,
      *>    SR-12.4.5.7.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-12_3_4_6_2-4-control
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.6.2 SR4 (COLLATING SEQUENCE clause). A refusal:
      *> the rule forbids line 16 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1582 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2002
      *> pilot by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4NEG.
      *> §2002:12.3.4.6.2 SR4: data-name-1 shall be the data-name of a
      *> RECORD KEY or ALTERNATE RECORD KEY clause of the entry.
      *> IDX-DATA is neither: the clause must be refused.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "SR4NEG.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
<<             COLLATING SEQUENCE OF IDX-DATA IS STD.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05  IDX-KEY  PIC X.
           05  IDX-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
