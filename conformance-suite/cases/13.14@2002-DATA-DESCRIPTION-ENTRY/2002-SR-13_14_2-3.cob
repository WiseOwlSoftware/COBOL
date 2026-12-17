      *>--- conformance-case
      *> id: 2002-SR-13_14_2-3
      *> rules: [2002-SR-13.14.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR3 (Data description entry). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 B REDEFINES A BASED PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY A.
           STOP RUN.
