      *>--- conformance-case
      *> id: SR-13_18_63_3-10
      *> rules: [SR-13.18.63.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR10 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B4 PIC 1(4) VALUE B"1010".
       01 B1 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
           DISPLAY B4
           DISPLAY B1
           IF B4 = B"1010"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
