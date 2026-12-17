      *>--- conformance-case
      *> id: 2002-FMT-13_16_58_1
      *> rules: [2002-FMT-13.16.58.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.1 (USAGE clause). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL4733 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3) USAGE BINARY UNSIGNED.
       PROCEDURE DIVISION.
           MOVE 5 TO X
           DISPLAY X
           STOP RUN.
