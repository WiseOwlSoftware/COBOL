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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Values are right (REVERSE "abcde"=edcba, INTEGER(7.5)=7,
      *> LENGTH=5), but the program DISPLAYs WS-N, an unedited numeric
      *> item, which breaks a portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FNTYPES2.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(5) VALUE "abcde".
000600 01 WS-N PIC 9(3) VALUE 0.
000700 01 WS-E PIC ZZ9.
000800 PROCEDURE DIVISION.
000900     DISPLAY FUNCTION REVERSE(WS-A)
001000     COMPUTE WS-N = FUNCTION INTEGER(7.5)
001100     MOVE WS-N TO WS-E
001200     DISPLAY WS-E
001300     COMPUTE WS-N = FUNCTION LENGTH(WS-A)
001400     MOVE WS-N TO WS-E
001500     DISPLAY WS-E
001600     STOP RUN.
