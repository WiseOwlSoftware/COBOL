      *>--- conformance-case
      *> id: 2002-GR-15_3_1-p1
      *> rules: [2002-GR-15.3.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQVEXP.
       PROCEDURE DIVISION.
           IF FUNCTION MOD(-11, 5) =
              -11 - 5 * FUNCTION INTEGER(-11 / 5)
              DISPLAY "MOD EQ"
           ELSE
              DISPLAY "MOD NE"
           END-IF
           IF FUNCTION SUM(7) = 7
              DISPLAY "SUM1 EQ"
           ELSE
              DISPLAY "SUM1 NE"
           END-IF
           IF FUNCTION SUM(7, 8) = 7 + 8
              DISPLAY "SUM2 EQ"
           ELSE
              DISPLAY "SUM2 NE"
           END-IF
           IF FUNCTION SUM(1, 2, 3) = 1 + 2 + 3
              DISPLAY "SUMN EQ"
           ELSE
              DISPLAY "SUMN NE"
           END-IF
           STOP RUN.
