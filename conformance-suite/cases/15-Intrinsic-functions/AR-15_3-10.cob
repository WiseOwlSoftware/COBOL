      *>--- conformance-case
      *> id: AR-15_3-10
      *> rules: [AR-15.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3 AR10 (Intrinsic functions). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 W PIC 99.
       01  W-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(A + 4, 2 * 5) TO W
           MOVE W TO W-E
           DISPLAY W-E
           MOVE FUNCTION MOD(A * 5, 4) TO W
           MOVE W TO W-E
           DISPLAY W-E
           COMPUTE W = FUNCTION INTEGER(A / 2 + 1)
           MOVE W TO W-E
           DISPLAY W-E
           MOVE FUNCTION MAX(A, 2) TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
