      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-3
      *> rules: [2014-SR-12.4.4.6.2-3, 2002-SR-12.3.4.6.2-3,
      *>    SR-12.4.5.7.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_6_2-3-control
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.6.2 SR3 (COLLATING SEQUENCE clause). A refusal:
      *> the rule forbids line 15 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1582 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r9 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C3CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c3cls.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS D
<<             COLLATING SEQUENCE FOR ALPHANUMERIC IS ANAT
               COLLATING SEQUENCE FOR NATIONAL IS NNAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 D PIC N(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
