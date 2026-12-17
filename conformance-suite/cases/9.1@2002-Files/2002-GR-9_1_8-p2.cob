      *>--- conformance-case
      *> id: 2002-GR-9_1_8-p2
      *> rules: [2002-GR-9.1.8-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.8 p2 (Files). A refusal: the rule forbids line 8 of
      *> the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1858 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SEQACC.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SEQ-FILE ASSIGN TO "SEQDATA"
000700         ORGANIZATION IS SEQUENTIAL
000800         ACCESS MODE IS RANDOM.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  SEQ-FILE.
001200 01  SEQ-REC PIC X(10).
001300 PROCEDURE DIVISION.
001400     DISPLAY "DONE".
001500     STOP RUN.
