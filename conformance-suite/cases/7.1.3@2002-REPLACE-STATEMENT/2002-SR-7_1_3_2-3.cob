      *>--- conformance-case
      *> id: 2002-SR-7_1_3_2-3
      *> rules: [2002-SR-7.1.3.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR3 (REPLACE statement). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2572 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PROG1.
000300 PROCEDURE DIVISION.
000400     REPLACE == , == BY == MSG ==.
000500     DISPLAY "OK".
000600     STOP RUN.
