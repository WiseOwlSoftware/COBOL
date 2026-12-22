      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-3
      *> rules: [2014-SR-13.18.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.2.2 SR3 (ANY LENGTH clause). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5979 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALUNREF.
      * SR3: contained program, subject not in the header.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       01 K PIC X(3).
       PROCEDURE DIVISION USING K.
           EXIT PROGRAM.
       END PROGRAM SUB.
       END PROGRAM ALUNREF.
