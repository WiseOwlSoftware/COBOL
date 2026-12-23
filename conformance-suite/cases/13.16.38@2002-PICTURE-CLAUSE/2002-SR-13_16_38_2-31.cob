      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-31
      *> rules: [2002-SR-13.16.38.2-31, 2014-SR-13.18.40.2-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR31 (PICTURE clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1664 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCPIC.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     LOCALE MY-LOC IS "C".
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-AMT PIC ZZZZ9 LOCALE IS OTHER-LOC SIZE IS 10.
001000 PROCEDURE DIVISION.
001100     STOP RUN.
