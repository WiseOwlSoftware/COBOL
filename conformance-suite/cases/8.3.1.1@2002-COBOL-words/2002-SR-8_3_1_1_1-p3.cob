      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p3
      *> rules: [2002-SR-8.3.1.1.1-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p3 (COBOL words). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2692 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WORDTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ALPHA PIC X VALUE "A".
       PROCEDURE DIVISION.
       ALPHA.
           DISPLAY "X"
           STOP RUN.
