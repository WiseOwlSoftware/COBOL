      *>--- conformance-case
      *> id: 2002-SR-6_2_3-1
      *> rules: [2002-SR-6.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.3 SR1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMTTST.
000300 PROCEDURE DIVISION.
000400     DISPLAY "LINE ONE".
000500*    DISPLAY "SHOULD NOT APPEAR".
000600*    THIS IS NOT COBOL SYNTAX AT ALL ((( "
000700     DISPLAY "LINE TWO".
000800*    STOP RUN.
000900     DISPLAY "LINE THREE".
001000     STOP RUN.
