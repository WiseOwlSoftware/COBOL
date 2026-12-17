      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-8
      *> rules: [2002-SR-13.16.42.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR8 (REDEFINES clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1656 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
           05 FLD-A PIC X(4).
           05 FLD-B REDEFINES FLD-A PIC 9(4).
           05 FLD-C REDEFINES FLD-B PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCD" TO FLD-A
           DISPLAY FLD-C
           STOP RUN.
