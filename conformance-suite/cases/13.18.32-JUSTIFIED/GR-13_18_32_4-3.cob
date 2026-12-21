      *>--- conformance-case
      *> id: GR-13_18_32_4-3
      *> rules: [GR-13.18.32.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.32.4 GR3 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTOMIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-PLAIN     PIC X(5).
       01  W-TRUNC     PIC X(5).
       01  W-JUST      PIC X(5) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           MOVE "AB" TO W-PLAIN
           MOVE "ABCDEFG" TO W-TRUNC
           MOVE "AB" TO W-JUST
           DISPLAY "[" W-PLAIN "]"
           DISPLAY "[" W-TRUNC "]"
           DISPLAY "[" W-JUST "]"
           STOP RUN.
