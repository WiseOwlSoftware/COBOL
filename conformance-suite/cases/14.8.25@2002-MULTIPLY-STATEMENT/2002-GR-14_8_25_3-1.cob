      *>--- conformance-case
      *> id: 2002-GR-14_8_25_3-1
      *> rules: [2002-GR-14.8.25.3-1, 2014-GR-14.9.25.3-1,
      *>    GR-14.9.26.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.25.3 GR1 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 6.
       01 B PIC 9(3) VALUE 7.
       01 C PIC 9(3) VALUE 5.
       01  B-E PIC ZZ9.
       01  C-E PIC ZZ9.
       01  A-E PIC ZZ9.
       PROCEDURE DIVISION.
           MULTIPLY A BY B.
           MOVE B TO B-E
           DISPLAY B-E.
           MULTIPLY 3 BY C.
           MOVE C TO C-E
           DISPLAY C-E.
           MOVE A TO A-E
           DISPLAY A-E.
           STOP RUN.
