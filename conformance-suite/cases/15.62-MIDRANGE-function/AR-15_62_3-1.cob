      *>--- conformance-case
      *> id: AR-15_62_3-1
      *> rules: [AR-15.62.3-1, RV-15.6-T21.56, RV-15.62.4-1,
      *>    2002-RV-15.50.3-1, 2014-RV-15.58.3-1, 1989-RV-A.2.26.4-1,
      *>    2014-AR-15.58.2-1, 2014-RV-15.6-T22.52]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §2023:15.62.4 RV1: "The equivalent arithmetic expression is
      *> ((FUNCTION MAX (argument-list) + FUNCTION MIN (argument-list)) / 2)".
      *> (2, 9, 4): (9 + 2) / 2 = 5.5, where the mean is 5.0 and the median
      *> 4. (1, 5, 3): (5 + 1) / 2 = 3.0.
      *> §2023:15.62.3 AR1 (MIDRANGE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1        PIC 9 VALUE 2.
       01  A2        PIC 9 VALUE 9.
       01  A3        PIC 9 VALUE 4.
       01  R1        PIC 9.9.
       01  R2        PIC 9.9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R1 = FUNCTION MIDRANGE(A1 A2 A3)
           DISPLAY R1
           COMPUTE R2 = FUNCTION MIDRANGE(1 5 3)
           DISPLAY R2
           STOP RUN.
