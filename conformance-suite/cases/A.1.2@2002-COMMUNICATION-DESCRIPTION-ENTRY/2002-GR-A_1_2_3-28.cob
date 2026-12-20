      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-28
      *> rules: [2002-GR-A.1.2.3-28]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR28 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDINIT.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 COMMUNICATION SECTION.
000600 CD TERM-CD FOR INITIAL I-O
000700     SYMBOLIC TERMINAL IS SYM-TERM.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     IF SYM-TERM = SPACES
001100         DISPLAY "SYMBOLIC TERMINAL SPACES"
001200     ELSE
001300         DISPLAY "SYMBOLIC TERMINAL NOT SPACES"
001400     END-IF
001500     STOP RUN.
