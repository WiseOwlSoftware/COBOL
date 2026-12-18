      *>--- conformance-case
      *> id: 2002-GR-6_1_1-p2
      *> rules: [2002-GR-6.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.1 p2 (Indicators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> If column 7 holds a national equivalent of an indicator (e.g.
      *> fullwidth asterisk U+FF0A), must the line be a comment, or may
      *> the compiler reject or treat it otherwise? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FIXIND.
000300 PROCEDURE DIVISION.
000400*    DISPLAY "COMMENT".
000500     DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
000600-    "123".
000700/    DISPLAY "PAGE".
000800     DISPLAY "END".
000900     STOP RUN.
