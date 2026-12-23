      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-7-2
      *> rules: [2014-SR-14.9.39.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.39.2 SR7 (STRING statement). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1651 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.39.2 SR7. A refusal: identifier-4 is a group item,
      *> not an elementary numeric integer item. Conforming control:
      *> 2014-SR-14_9_39_2-7-legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       01 P.
          05 P1 PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "AB" DELIMITED BY SIZE INTO R WITH POINTER P.
           STOP RUN.
