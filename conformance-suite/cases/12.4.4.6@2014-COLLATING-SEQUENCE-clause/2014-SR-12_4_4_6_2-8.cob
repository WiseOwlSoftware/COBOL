      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-8
      *> rules: [2014-SR-12.4.4.6.2-8, 2002-SR-12.3.4.6.2-7,
      *>    SR-12.4.5.7.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_6_2-8-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.6.2 SR8 (COLLATING SEQUENCE clause). A refusal:
      *> the rule forbids line 15 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1582 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r9 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c8d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS RK SOURCE IS K D
               COLLATING SEQUENCE OF RK IS ANAT
<<             COLLATING SEQUENCE OF RK IS ANAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
