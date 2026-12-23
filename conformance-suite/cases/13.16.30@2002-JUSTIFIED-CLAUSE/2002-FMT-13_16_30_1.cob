      *>--- conformance-case
      *> id: 2002-FMT-13_16_30_1
      *> rules: [2002-FMT-13.16.30.1, 2014-FMT-13.18.32.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.30.1 (JUSTIFIED clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1941 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) JUSTIFIED LEFT.
       PROCEDURE DIVISION.
           MOVE "AB" TO WS-A
           DISPLAY WS-A
           STOP RUN.
