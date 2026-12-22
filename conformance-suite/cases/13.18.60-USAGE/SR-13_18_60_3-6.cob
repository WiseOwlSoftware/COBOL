      *>--- conformance-case
      *> id: SR-13_18_60_3-6
      *> rules: [SR-13.18.60.3-6, 2014-FMT-13.18.60.1,
      *>    2014-SR-13.18.60.2-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR6 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPABB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) COMP VALUE -123.
       01 B PIC S9(4) COMPUTATIONAL VALUE -123.
       01 D PIC -9(4).
       PROCEDURE DIVISION.
           ADD 1 TO A.
           MOVE A TO D.
           DISPLAY D.
           IF FUNCTION BYTE-LENGTH(A) = FUNCTION BYTE-LENGTH(B)
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFF"
           END-IF.
           IF A = B + 1
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "UNEQUAL"
           END-IF.
           STOP RUN.
