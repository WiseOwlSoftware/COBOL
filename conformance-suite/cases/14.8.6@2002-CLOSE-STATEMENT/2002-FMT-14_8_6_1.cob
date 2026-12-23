      *>--- conformance-case
      *> id: 2002-FMT-14_8_6_1
      *> rules: [2002-FMT-14.8.6.1, 2014-FMT-14.9.6.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.6.1 (CLOSE statement). A refusal: the rule forbids
      *> line 14 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CLOSEREF.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT OUT-FILE ASSIGN TO "CLOSEREF.DAT"
000700         ORGANIZATION IS SEQUENTIAL.
000800 DATA DIVISION.
000900 FILE SECTION.
001000 FD  OUT-FILE.
001100 01  OUT-REC PIC X(10).
001200 PROCEDURE DIVISION.
001300     OPEN OUTPUT OUT-FILE
001400     CLOSE OUT-FILE REEL WITH LOCK
001500     STOP RUN.
