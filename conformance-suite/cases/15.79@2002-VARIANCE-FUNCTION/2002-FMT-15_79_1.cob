      *>--- conformance-case
      *> id: 2002-FMT-15_79_1
      *> rules: [2002-FMT-15.79.1, 2014-FMT-15.91.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.79.1 (VARIANCE function). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1504 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4)V9(4).
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION VARIANCE.
           DISPLAY W.
           STOP RUN.
