      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-6
      *> rules: [2002-SR-13.16.55.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR6 (TYPE clause). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1532 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF STRONG.
           05 T-A PIC X(3).
       01 W-GRP.
           05 W-N PIC X.
           05 W-X TYPE T-REC.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
