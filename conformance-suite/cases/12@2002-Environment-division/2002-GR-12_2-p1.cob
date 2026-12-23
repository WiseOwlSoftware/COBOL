      *>--- conformance-case
      *> id: 2002-GR-12_2-p1
      *> rules: [2002-GR-12.2-p1, 2014-GR-12.3-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2 p1 (Environment division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CFGTEST.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
000700 REPOSITORY.
000800     FUNCTION UPPER-CASE INTRINSIC.
000900 DATA DIVISION.
001000 WORKING-STORAGE SECTION.
001100 01 WS-X PIC X(3) VALUE "abc".
001200 01 WS-H PIC X(2) VALUE "1F".
001300 PROCEDURE DIVISION.
001400     DISPLAY UPPER-CASE (WS-X)
001500     IF WS-H IS HEXDIG
001600         DISPLAY "HEX"
001700     ELSE
001800         DISPLAY "NOT HEX"
001900     END-IF
002000     STOP RUN.
