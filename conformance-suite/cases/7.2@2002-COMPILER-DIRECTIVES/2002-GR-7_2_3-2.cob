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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> "During the compilation stage, compiler directives are
      *> processed in the order encountered"; each IF reads a variable
      *> defined once, so any order of processing the DEFINEs gives the
      *> same output; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
001100     >>DEFINE XVAR AS 2 OVERRIDE
001200     >>IF XVAR = 2
001300     DISPLAY "X-TWO"
001400     >>ELSE
001500     DISPLAY "X-NOT-TWO"
001600     >>END-IF
001700     STOP RUN.
