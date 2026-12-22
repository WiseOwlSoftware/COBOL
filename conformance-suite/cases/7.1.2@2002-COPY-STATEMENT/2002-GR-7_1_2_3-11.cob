      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-11
      *> rules: [2002-GR-7.1.2.3-11, 2014-GR-7.2.2.3-11]
      *> files: [INNER.cpy, OUTER.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR11 (COPY statement). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1640 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY OUTER REPLACING ==X-UNUSED== BY ==Y-UNUSED==.
       PROCEDURE DIVISION.
           DISPLAY W-ITEM.
           STOP RUN.
