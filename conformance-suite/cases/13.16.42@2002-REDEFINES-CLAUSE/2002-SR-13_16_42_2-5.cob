      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-5
      *> rules: [2002-SR-13.16.42.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR5 (REDEFINES clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1654 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
           05 A.
               10 A1 PIC XX VALUE "AB".
       01 R2.
           05 B REDEFINES A PIC XX.
       PROCEDURE DIVISION.
           DISPLAY B.
           STOP RUN.
