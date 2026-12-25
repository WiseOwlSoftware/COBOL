      *>--- conformance-case
      *> id: SR-6_3_4-3
      *> rules: [SR-6.3.4-3, SR-6.3.6-p1, GR-6.3.5-p8, 2014-SR-6.3.3-3,
      *>    2014-SR-6.3.5-p1, 2002-SR-6.2.5-p1, 2002-SR-6.2.3-3,
      *>    2014-GR-6.3.4-p9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.3.4 SR3 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. BLANKLN.
000300
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  WS-A  PIC X(5)
000700
000800         VALUE "HELLO".
000900 PROCEDURE DIVISION.
001000     DISPLAY
001100
001200         WS-A
001300
001400     DISPLAY "DONE"
001500     STOP RUN.
