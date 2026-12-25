      *>--- conformance-case
      *> id: 2002-GR-6_1_2-T1_2
      *> rules: [2002-GR-6.1.2-T1.2, 2014-GR-6.2.2-T1.2,
      *>    2002-GR-6.1.2-T1.4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.1.2 Table 1 row 2 (Indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DIRIND.
000300 >>DEFINE CVAR AS 1
000400 PROCEDURE DIVISION.
000500 >> IF CVAR = 1
000600     DISPLAY "DIRECTIVE OK"
000700 >>ELSE
000800     DISPLAY "DIRECTIVE IGNORED"
000900 >> END-IF
001000     DISPLAY "END"
001100     STOP RUN.
