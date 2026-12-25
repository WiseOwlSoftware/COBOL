      *>--- conformance-case
      *> id: 2002-GR-14_8_25_3-2
      *> rules: [2002-GR-14.8.25.3-2, 2014-GR-14.9.25.3-2,
      *>    FMT-14.9.26.2, GR-14.9.26.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.25.3 GR2 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 12.
       01 B PIC 9(3) VALUE 5.
       01 C PIC 9(4) VALUE 0.
       01 D PIC 9(4) VALUE 0.
       01  C-E PIC ZZZ9.
       01  D-E PIC ZZZ9.
       01  B-E PIC ZZ9.
       PROCEDURE DIVISION.
           MULTIPLY A BY B GIVING C D.
           MOVE C TO C-E
           DISPLAY C-E.
           MOVE D TO D-E
           DISPLAY D-E.
           MOVE B TO B-E
           DISPLAY B-E.
           MULTIPLY 3 BY 7 GIVING C.
           MOVE C TO C-E
           DISPLAY C-E.
           STOP RUN.
