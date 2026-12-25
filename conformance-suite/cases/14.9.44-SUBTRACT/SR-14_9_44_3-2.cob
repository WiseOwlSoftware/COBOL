      *>--- conformance-case
      *> id: SR-14_9_44_3-2
      *> rules: [SR-14.9.44.3-2, 2014-FMT-14.9.40.1,
      *>    2014-SR-14.9.40.2-2, FMT-14.9.44.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.3 SR2 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A           PIC 9(3) VALUE 10.
       01  B           PIC 9(3) VALUE 25.
       01  C           PIC 9(3) VALUE 100.
       01  D           PIC 9(3) VALUE 0.
       01  B-E PIC ZZ9.
       01  C-E PIC ZZ9.
       01  D-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT A FROM B
           MOVE B TO B-E
           DISPLAY B-E
           SUBTRACT A B FROM C
           MOVE C TO C-E
           DISPLAY C-E
           SUBTRACT A FROM B GIVING D
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
