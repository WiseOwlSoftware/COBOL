      *>--- conformance-case
      *> id: 2002-GR-7_2_3-2
      *> rules: [2002-GR-7.2.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.3 GR2 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DIRORD2.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     >>DEFINE XVAR AS 1
000600     >>IF XVAR = 1
000700     DISPLAY "X-ONE"
000800     >>ELSE
000900     DISPLAY "X-OTHER"
001000     >>END-IF
001100     >>DEFINE YVAR AS 2
001200     >>IF YVAR = 2
001300     DISPLAY "Y-TWO"
001400     >>ELSE
001500     DISPLAY "Y-OTHER"
001600     >>END-IF
001700     STOP RUN.
