      *>--- conformance-case
      *> id: 2002-RV-15_14-p2
      *> rules: [2002-RV-15.14-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.14 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NATFN.
000300 PROCEDURE DIVISION.
000400     IF FUNCTION DISPLAY-OF(FUNCTION CHAR-NATIONAL(66)) =
000500        FUNCTION DISPLAY-OF(FUNCTION CHAR-NATIONAL(66))
000600         DISPLAY "OK"
000700     ELSE
000800         DISPLAY "BAD"
000900     END-IF
001000     STOP RUN.
