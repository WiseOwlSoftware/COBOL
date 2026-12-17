      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-1
      *> rules: [2002-SR-13.16.55.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR1 (TYPE clause). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1557 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
           05 X PIC X.
           05 Y SAME AS GRP.
       01 GRP.
           05 A TYPE T1.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
