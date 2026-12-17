      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-4
      *> rules: [2002-SR-13.16.55.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR4 (TYPE clause). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1697 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-STRONG TYPEDEF STRONG.
          05 T-F PIC X(4).
       01 W-A TYPE T-STRONG.
       01 W-B REDEFINES W-A PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
