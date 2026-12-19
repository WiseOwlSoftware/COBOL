      *>--- conformance-case
      *> id: 2002-RV-15_12-p2
      *> rules: [2002-RV-15.12-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.12 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. INTFTYPE.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC X(7).
000600 01 W PIC 9(4).
       01  W-E PIC ZZZ9.
000700 PROCEDURE DIVISION.
000800     COMPUTE W = FUNCTION MOD (FUNCTION BYTE-LENGTH (X) 3)
           MOVE W TO W-E
000900     DISPLAY W-E
001000     STOP RUN.
