      *>--- conformance-case
      *> id: 2002-GR-15_5-p3
      *> rules: [2002-GR-15.5-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 p3 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FNTYPES2.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(5) VALUE "abcde".
000600 01 WS-N PIC 9(3).
000700 PROCEDURE DIVISION.
000800     DISPLAY FUNCTION REVERSE(WS-A)
000900     COMPUTE WS-N = FUNCTION INTEGER(7.5)
001000     DISPLAY WS-N
001100     COMPUTE WS-N = FUNCTION LENGTH(WS-A)
001200     DISPLAY WS-N
001300     STOP RUN.
