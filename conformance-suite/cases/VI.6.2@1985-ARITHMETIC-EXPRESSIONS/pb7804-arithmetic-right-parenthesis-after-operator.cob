      *>--- conformance-case
      *> id: pb7804-arithmetic-right-parenthesis-after-operator
      *> rules: [1985-SR-VI.6.2.3-3, 2002-SR-8.8.1.1-4, GR-8.8.1.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO table of the combinations of symbols in arithmetic
      *> expressions (1985 VI.6.2.3 SR3, 2002 and 2014 8.8.1.1 Table 4,
      *> 2023 8.8.1.2 Table 3): a right parenthesis may not follow a
      *> binary operator. The permitted pairs run in
      *> pb7804_arithmetic_pairs_permitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7804AP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 3.
       01 B PIC 9(4) VALUE 2.
       01 C PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE C = (A + ) * B.
           MOVE C TO E.
           DISPLAY E.
           STOP RUN.
