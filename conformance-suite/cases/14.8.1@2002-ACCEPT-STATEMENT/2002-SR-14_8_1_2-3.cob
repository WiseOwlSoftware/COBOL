      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-3
      *> rules: [2002-SR-14.8.1.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.2 SR3 (ACCEPT statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0818 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(8).
       01 WS-X PIC X(8).
       PROCEDURE DIVISION.
           ACCEPT WS-A FROM DATE YYYYMMDD.
           STOP RUN.
