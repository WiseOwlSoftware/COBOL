      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-2
      *> rules: [2014-SR-14.9.36.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.2 SR2 (SORT statement). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5989 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2TBL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET N-NAT FOR NATIONAL IS UCS-4
           ALPHABET A-AN IS "CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       PROCEDURE DIVISION.
           MOVE "ABC" TO T
           SORT E ON ASCENDING KEY E
               COLLATING SEQUENCE IS N-NAT
           DISPLAY "T=" T
           STOP RUN.
