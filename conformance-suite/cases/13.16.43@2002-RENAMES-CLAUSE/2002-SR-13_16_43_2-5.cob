      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-5
      *> rules: [2002-SR-13.16.43.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR5 (RENAMES clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2740 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
           05 A PIC X(2) VALUE "AB".
           05 B PIC X(2) VALUE "CD".
       66 R RENAMES REC.
       PROCEDURE DIVISION.
           DISPLAY R.
           STOP RUN.
