      *>--- conformance-case
      *> id: 2002-FMT-14_8_1_1
      *> rules: [2002-FMT-14.8.1.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.1 (ACCEPT statement). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0307 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9(8).
       PROCEDURE DIVISION.
           ACCEPT WS-D FROM DATE YYYYDDD.
           DISPLAY "OK".
           STOP RUN.
