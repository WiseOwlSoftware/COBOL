      *>--- conformance-case
      *> id: 2002-SR-13_16_27_2-1
      *> rules: [2002-SR-13.16.27.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR1 (GROUP-USAGE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1653 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. GUTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  E PIC N(3) USAGE NATIONAL GROUP-USAGE NATIONAL.
000600 PROCEDURE DIVISION.
000700     DISPLAY "OK".
000800     STOP RUN.
