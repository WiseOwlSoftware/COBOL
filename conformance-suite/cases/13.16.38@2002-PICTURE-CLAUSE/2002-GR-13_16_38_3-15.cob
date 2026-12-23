      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-15
      *> rules: [2002-GR-13.16.38.3-15, 2014-GR-13.18.40.3-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR15 (PICTURE clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1675 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PICF2.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N PIC 9(3) VALUE 5.
000600 01 E PIC 9(5).99 LOCALE SIZE 12.
000700 PROCEDURE DIVISION.
000800     ADD 1 TO E.
000900     STOP RUN.
