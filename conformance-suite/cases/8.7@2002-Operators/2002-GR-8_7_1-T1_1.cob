      *>--- conformance-case
      *> id: 2002-GR-8_7_1-T1_1
      *> rules: [2002-GR-8.7.1-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.1 Table 1 row 1 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 12.
       01 B PIC 9(3) VALUE 30.
       01 C PIC 9(3) VALUE 0.
       01  C-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE C = A + B
           MOVE C TO C-E
           DISPLAY C-E
           COMPUTE C = A + B + 7
           MOVE C TO C-E
           DISPLAY C-E
           STOP RUN.
