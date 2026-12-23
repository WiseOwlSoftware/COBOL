      *>--- conformance-case
      *> id: SR-14_9_26_3-3
      *> rules: [SR-14.9.26.3-3, 2014-FMT-14.9.25.1,
      *>    2014-SR-14.9.25.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.26.3 SR3 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3).
       01 Y PIC 9(3) VALUE 5.
       01  X-E PIC ZZ9.
       01  Y-E PIC ZZ9.
       PROCEDURE DIVISION.
           MULTIPLY 3 BY 4 GIVING X.
           MOVE X TO X-E
           DISPLAY X-E.
           MULTIPLY 2.5 BY Y.
           MOVE Y TO Y-E
           DISPLAY Y-E.
           STOP RUN.
