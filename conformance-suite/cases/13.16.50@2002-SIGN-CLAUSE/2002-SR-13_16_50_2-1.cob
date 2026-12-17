      *>--- conformance-case
      *> id: 2002-SR-13_16_50_2-1
      *> rules: [2002-SR-13.16.50.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.50.2 SR1 (SIGN clause). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2422 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 SIGN IS LEADING SEPARATE VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY X.
           STOP RUN.
