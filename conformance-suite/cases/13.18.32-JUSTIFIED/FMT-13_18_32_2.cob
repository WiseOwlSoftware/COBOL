      *>--- conformance-case
      *> id: FMT-13_18_32_2
      *> rules: [FMT-13.18.32.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.32.2 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-FLD PIC X(6) JUSTIFIED RIGHT.
       01 B-FLD PIC X(6) JUST.
       01 C-FLD PIC X(3) JUSTIFIED.
       01 D-FLD PIC X(5) JUST RIGHT.
       PROCEDURE DIVISION.
           MOVE "ABC" TO A-FLD
           MOVE "XY" TO B-FLD
           MOVE "12345" TO C-FLD
           MOVE "Q" TO D-FLD
           DISPLAY "[" A-FLD "]"
           DISPLAY "[" B-FLD "]"
           DISPLAY "[" C-FLD "]"
           DISPLAY "[" D-FLD "]"
           STOP RUN.
