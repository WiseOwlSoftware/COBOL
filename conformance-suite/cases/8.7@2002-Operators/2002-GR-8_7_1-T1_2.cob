      *>--- conformance-case
      *> id: 2002-GR-8_7_1-T1_2
      *> rules: [2002-GR-8.7.1-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.1 Table 1 row 2 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 10.
       01 B PIC 99 VALUE 3.
       01 D PIC 99 VALUE 2.
       01 C PIC 99 VALUE 0.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE C = A - B
           MOVE C TO C-E
           DISPLAY C-E
           COMPUTE C = A - B - D
           MOVE C TO C-E
           DISPLAY C-E
           COMPUTE C = A - (B - D)
           MOVE C TO C-E
           DISPLAY C-E
           STOP RUN.
