      *>--- conformance-case
      *> id: SR-13_18_40_3-35
      *> rules: [SR-13.18.40.3-35, 2014-SR-13.18.40.2-11,
      *>    SR-13.18.40.3-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR35 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIC31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(31) VALUE 1234567890123456789012345678901.
       01  N-E PIC ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE N TO N-E
           DISPLAY N-E
           MOVE 7 TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
