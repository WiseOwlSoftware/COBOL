      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-7
      *> rules: [2002-SR-13.16.42.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR7 (REDEFINES clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2915 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 FLD-A PIC X(4) VALUE "ABCD".
          05 FLD-B REDEFINES FLD-A OF GRP PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY FLD-B.
           STOP RUN.
