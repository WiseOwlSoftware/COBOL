      *>--- conformance-case
      *> id: 2002-FMT-15_17_1
      *> rules: [2002-FMT-15.17.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.17.1 (DATE-OF-INTEGER function). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1504 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(8).
       PROCEDURE DIVISION.
           COMPUTE D = FUNCTION DATE-OF-INTEGER (1 2)
           DISPLAY D
           STOP RUN.
