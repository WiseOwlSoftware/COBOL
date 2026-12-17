      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-6
      *> rules: [2002-SR-8.4.1.2.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR6 (Subscripts). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2363 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
           05 T-ITEM PIC 9 OCCURS 3 TIMES VALUE 2.
       01 X PIC 99.
       PROCEDURE DIVISION.
           MOVE T-ITEM(ALL) TO X.
           DISPLAY X.
           STOP RUN.
