      *>--- conformance-case
      *> id: GR-14_9_26_4-3
      *> rules: [GR-14.9.26.4-3, 2014-GR-14.9.25.3-3,
      *>    2014-FMT-14.9.25.1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.26.4 GR3 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT1.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9 VALUE 1.5.
       01 B PIC 9V99 VALUE 2.50.
       01 C PIC 9.99.
       01 D PIC 9.9.
       PROCEDURE DIVISION.
           MULTIPLY A BY B.
           MOVE B TO C.
           DISPLAY C.
           MULTIPLY A BY B GIVING D ROUNDED.
           DISPLAY D.
           MULTIPLY 4 BY A GIVING D.
           DISPLAY D.
           MULTIPLY 3 BY A.
           MOVE A TO D.
           DISPLAY D.
           STOP RUN.
