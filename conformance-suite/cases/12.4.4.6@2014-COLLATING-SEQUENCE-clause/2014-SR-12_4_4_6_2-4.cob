      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-4
      *> rules: [2014-SR-12.4.4.6.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.6.2 SR4 (COLLATING SEQUENCE clause). A refusal:
      *> the rule forbids line 14 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1582 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r9 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c4d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               COLLATING SEQUENCE OF GK IS ANAT
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "c4dg.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS GK.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 D PIC X(3).
       FD G.
       01 GR1.
          05 GK PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
