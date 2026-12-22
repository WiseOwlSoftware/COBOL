      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-6
      *> rules: [2014-SR-12.4.4.5.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.5.2 SR6 (ALTERNATE RECORD KEY clause). A refusal:
      *> the rule forbids line 15 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1583 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r9 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A6D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a6d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS N1 N2
               COLLATING SEQUENCE OF AK IS ANAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 N1 PIC N.
          05 N2 PIC N.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
