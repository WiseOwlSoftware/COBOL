      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-6
      *> rules: [2002-SR-8.4.1.1-6, 2014-SR-8.4.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 SR6 (Uniqueness of reference). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1639 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
           05 FLD PIC X(3) VALUE "AAA".
       01 GRP-B.
           05 FLD PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
           DISPLAY FLD.
           STOP RUN.
