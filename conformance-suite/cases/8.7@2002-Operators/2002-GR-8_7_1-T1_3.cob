      *>--- conformance-case
      *> id: 2002-GR-8_7_1-T1_3
      *> rules: [2002-GR-8.7.1-T1.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.1 Table 1 row 3 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULTOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 6.
       01 B PIC 99 VALUE 7.
       01 C PIC 999 VALUE 0.
       01 D PIC 999 VALUE 0.
       01  C-E PIC ZZ9.
       01  D-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE C = A * B.
           MOVE C TO C-E
           DISPLAY C-E.
           COMPUTE D = 12 * 10.
           MOVE D TO D-E
           DISPLAY D-E.
           STOP RUN.
