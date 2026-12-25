      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-7-2
      *> rules: [2014-SR-12.4.4.6.2-7, 2002-SR-12.3.4.6.2-6,
      *>    SR-12.4.5.7.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_6_2-7-2-control
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.6.2 SR7 (COLLATING SEQUENCE clause). A refusal:
      *> the rule forbids line 14 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1583 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r9 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C7N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c7n.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
<<             COLLATING SEQUENCE OF K IS ANAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC N(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
