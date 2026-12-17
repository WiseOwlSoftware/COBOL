      *>--- conformance-case
      *> id: 2002-SR-6_2_4-p1
      *> rules: [2002-SR-6.2.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.4 p1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONTPROG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-X
000600         PIC X(5)
000700         VALUE "HELLO".
000800 PROCEDURE DIVISION.
000900     DISPLAY
001000         WS-X
001100         " WORLD".
001200     STOP RUN.
