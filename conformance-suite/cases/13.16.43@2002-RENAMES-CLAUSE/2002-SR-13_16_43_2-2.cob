      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-2
      *> rules: [2002-SR-13.16.43.2-2, 2014-SR-13.18.45.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR2 (RENAMES clause). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1655 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  A1  PIC XX VALUE "AB".
           05  A2  PIC XX VALUE "CD".
       01  REC2.
           05  B1  PIC XX VALUE "EF".
           05  B2  PIC XX VALUE "GH".
       66  RN RENAMES A1 THRU A2.
       PROCEDURE DIVISION.
           DISPLAY RN.
           STOP RUN.
