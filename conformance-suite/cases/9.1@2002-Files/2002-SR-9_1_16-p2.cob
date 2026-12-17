      *>--- conformance-case
      *> id: 2002-SR-9_1_16-p2
      *> rules: [2002-SR-9.1.16-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.16 p2 (Files). A refusal: the rule forbids line 12 of
      *> the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1692 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SORTREF.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SORT-FILE ASSIGN TO "SORTWK".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 SD  SORT-FILE.
001000 01  SORT-REC PIC X(10).
001100 PROCEDURE DIVISION.
001200     OPEN INPUT SORT-FILE.
001300     STOP RUN.
