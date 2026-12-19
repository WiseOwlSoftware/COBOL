      *>--- conformance-case
      *> id: AR-15_62_3-1
      *> rules: [AR-15.62.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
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
           MOVE FUNCTION MIDRANGE(A1 A2 A3) TO R1
           DISPLAY R1
           MOVE FUNCTION MIDRANGE(1 5 3) TO R2
           DISPLAY R2
           STOP RUN.
