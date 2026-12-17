      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-4
      *> rules: [2002-SR-13.16.42.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR4 (REDEFINES clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2739 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFCD.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-REC-A PIC X(87).
       01 CD-REC-B REDEFINES CD-REC-A PIC X(87).
       PROCEDURE DIVISION.
           STOP RUN.
