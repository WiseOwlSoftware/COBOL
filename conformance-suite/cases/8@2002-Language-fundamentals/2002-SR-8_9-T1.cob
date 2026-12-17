      *>--- conformance-case
      *> id: 2002-SR-8_9-T1
      *> rules: [2002-SR-8.9-T1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.9 Table 1 (Language fundamentals). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0901 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RSVTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 ANYCASE PIC X VALUE "A".
000600 PROCEDURE DIVISION.
000700     DISPLAY "OK".
000800     STOP RUN.
