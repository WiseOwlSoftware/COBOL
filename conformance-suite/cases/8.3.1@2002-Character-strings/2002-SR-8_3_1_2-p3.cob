      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2-p3
      *> rules: [2002-SR-8.3.1.2-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2 p3 (Character-strings). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2630 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
           MOVE X"4G" TO W.
           STOP RUN.
