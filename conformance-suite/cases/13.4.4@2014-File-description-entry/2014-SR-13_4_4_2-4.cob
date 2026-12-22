      *>--- conformance-case
      *> id: 2014-SR-13_4_4_2-4
      *> rules: [2014-SR-13.4.4.2-4, 2014-SR-13.4.4.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.2 SR4; §2014:13.4.4.2 SR6 (File description
      *> entry). A refusal: the rule forbids line 15 of the program
      *> below, and WiseOwl refuses it at 2014 with COBOL2604 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> inventory-2014 r10 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> Witness for 2014-SR-13.4.4.2-4 and -6: a format 1 clause (LINAGE)
      *> in the entry of an indexed file; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXFDL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ix.dat" ORGANIZATION IS INDEXED
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 R.
          05 K PIC X.
          05 D PIC X(3).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
