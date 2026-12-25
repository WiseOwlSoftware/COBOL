      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-12-2
      *> rules: [2002-SR-13.3.5.2-4, 2002-SR-14.8.47.2-12,
      *>    2014-SR-13.4.5.2-4, SR-13.4.6.3-4, 2014-SR-14.9.47.2-12,
      *>    2014-SR-9.1.16-p2, 2014-SR-9.1.17-p2,
      *>    1985-SR-XI.3.2.3-3, 2002-SR-9.1.16-p2, SR-9.1.19-p2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-14_8_47_2-12-2-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR12 (WRITE statement). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1692 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. WRSD.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SFILE ASSIGN TO "SORTWK".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 SD  SFILE.
001000 01  SREC PIC X(10).
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
<<1300     WRITE SREC.
001400     STOP RUN.
