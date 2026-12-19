      *>--- conformance-case
      *> id: GR-7_3_6_3-3
      *> rules: [GR-7.3.6.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: CONSTANT AS ( 7 / 2 ) * 2 is 7 only if the
      *> intermediate 3.5 is kept; the precision of intermediate results
      *> is the implementor's (§2023:7.3.6.2 SR2).
      *> §2023:7.3.6.3 GR3 (Compile-time arithmetic expressions). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTAEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-HALF CONSTANT AS 7 / 2.
       01 C-NEG CONSTANT AS 0 - 7 / 2.
       01 C-MUL CONSTANT AS ( 7 / 2 ) * 2.
       01 D-HALF PIC 9.
       01 D-NEG PIC S9 SIGN LEADING SEPARATE.
       01 D-MUL PIC 99.
       PROCEDURE DIVISION.
           MOVE C-HALF TO D-HALF
           MOVE C-NEG TO D-NEG
           MOVE C-MUL TO D-MUL
           DISPLAY D-HALF
           DISPLAY D-NEG
           DISPLAY D-MUL
           STOP RUN.
