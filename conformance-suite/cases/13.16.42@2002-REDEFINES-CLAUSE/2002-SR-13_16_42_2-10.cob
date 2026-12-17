      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-10
      *> rules: [2002-SR-13.16.42.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR10 (REDEFINES clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2406 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 B REDEFINES A PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
           DISPLAY B.
           STOP RUN.
