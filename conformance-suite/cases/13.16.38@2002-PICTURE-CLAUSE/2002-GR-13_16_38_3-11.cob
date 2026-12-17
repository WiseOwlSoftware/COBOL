      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-11
      *> rules: [2002-GR-13.16.38.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR11 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1934 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC SV.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
