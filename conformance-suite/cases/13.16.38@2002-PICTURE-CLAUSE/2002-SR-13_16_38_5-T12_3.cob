      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_3
      *> rules: [2002-SR-13.16.38.5-T12.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 3 (PICTURE clause). A refusal:
      *> the rule forbids line 5 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1934 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.9.9.
       PROCEDURE DIVISION.
           MOVE 1 TO A
           DISPLAY A
           STOP RUN.
