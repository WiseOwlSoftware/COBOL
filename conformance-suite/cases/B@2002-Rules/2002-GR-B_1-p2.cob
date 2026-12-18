      *>--- conformance-case
      *> id: 2002-GR-B_1-p2
      *> rules: [2002-GR-B.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.1 p2 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: Does B.1 p2, an
      *> editorial note on how the informative annex is laid out, impose
      *> any requirement on a compiler or program that a test could
      *> observe? If not, no program can witness it. Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. B1TEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC 9(3) VALUE 123.
000600 01 WS-B PIC X(4) VALUE "ABCD".
000700 PROCEDURE DIVISION.
000800     DISPLAY "VALUE " WS-A
000900     DISPLAY WS-B
001000     STOP RUN.
