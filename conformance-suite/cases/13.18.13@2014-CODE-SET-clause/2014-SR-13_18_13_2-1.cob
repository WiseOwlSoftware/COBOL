      *>--- conformance-case
      *> id: 2014-SR-13_18_13_2-1
      *> rules: [2014-SR-13.18.13.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.13.2 SR1 (CODE-SET clause). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1672 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET FOR ALPHANUMERIC IS A-NAT.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
