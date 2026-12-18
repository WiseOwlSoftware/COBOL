      *>--- conformance-case
      *> id: 2002-SR-6_1_2_1-5-legal
      *> rules: [2002-SR-6.1.2.1-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR5 (Floating indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FLOATC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  X PIC X(6) VALUE "ABC"-
000600     "DEF".
000700 PROCEDURE DIVISION.
000800     DISPLAY X.
000900     DISPLAY "[" X "]".
001000     STOP RUN.
