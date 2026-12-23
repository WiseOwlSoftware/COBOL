      *>--- conformance-case
      *> id: SR-14_9_26_3-1
      *> rules: [SR-14.9.26.3-1, 2014-FMT-14.9.25.1,
      *>    2014-SR-14.9.25.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.26.3 SR1 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 12.
       01 B PIC 9(5) VALUE 25.
       01 C PIC 9(5) VALUE 0.
       01  B-E PIC ZZZZ9.
       01  C-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           MULTIPLY A BY B.
           MOVE B TO B-E
           DISPLAY B-E.
           MULTIPLY A BY B GIVING C.
           MOVE C TO C-E
           DISPLAY C-E.
           STOP RUN.
