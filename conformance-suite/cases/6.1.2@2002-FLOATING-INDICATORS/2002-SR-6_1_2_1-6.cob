      *>--- conformance-case
      *> id: 2002-SR-6_1_2_1-6
      *> rules: [2002-SR-6.1.2.1-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR6 (Floating indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONTLIT.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
000600-    "0123".
000700     STOP RUN.
