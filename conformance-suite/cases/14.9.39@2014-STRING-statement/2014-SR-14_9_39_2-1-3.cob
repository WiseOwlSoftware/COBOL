      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-1-3
      *> rules: [2014-SR-14.9.39.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.39.2 SR1 (STRING statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2306 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063I3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AB,C".
       01 R PIC X(9).
       01 NR PIC N(9).
       01 ND PIC N VALUE N",".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING A DELIMITED BY SIZE INTO NR.
           STOP RUN.
