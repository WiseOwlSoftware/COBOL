      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-1-2
      *> rules: [2014-SR-13.18.2.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.2.2 SR1 (ANY LENGTH clause). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5977 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPIC9.
      * SR1: picture symbol 9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9 ANY LENGTH.
       PROCEDURE DIVISION USING L.
           EXIT PROGRAM.
       END PROGRAM SUB.
       END PROGRAM ALPIC9.
