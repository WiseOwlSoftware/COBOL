      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-1-2
      *> rules: [2002-SR-14.8.24.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR1 (MOVE statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0809 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MOVETEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 P1 USAGE POINTER.
000600 01 P2 USAGE POINTER.
000700 01 A PIC X VALUE "A".
000800 01 B PIC X.
000900 PROCEDURE DIVISION.
001000     MOVE P1 TO P2.
001100     DISPLAY "DONE".
001200     STOP RUN.
