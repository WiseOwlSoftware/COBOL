      *>--- conformance-case
      *> id: 2002-SR-13_14_2-6
      *> rules: [2002-SR-13.14.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR6 (Data description entry). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2404 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLOBTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-FLD PIC X(3) VALUE "ABC" GLOBAL.
       PROCEDURE DIVISION.
           DISPLAY WS-FLD.
           STOP RUN.
