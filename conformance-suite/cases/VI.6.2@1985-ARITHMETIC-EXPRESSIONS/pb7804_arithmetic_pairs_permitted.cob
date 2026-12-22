      *>--- conformance-case
      *> id: pb7804_arithmetic_pairs_permitted
      *> rules: [1985-SR-VI.6.2.3-3, 2002-SR-8.8.1.1-4, GR-8.8.1.2-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> ISO table of the combinations of symbols in arithmetic
      *> expressions (1985 VI.6.2.3 SR3, 2002 and 2014 8.8.1.1 Table 4,
      *> 2023 8.8.1.2 Table 3): a unary operator may follow a binary
      *> operator or a left parenthesis, and a binary operator a right
      *> parenthesis. A + (- B) is 3 - 2 = 1; (A + B) * B is 5 * 2 =
      *> 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7804AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 3.
       01 B PIC 9(4) VALUE 2.
       01 C PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE C = A + (- B).
           MOVE C TO E.
           DISPLAY E.
           COMPUTE C = (A + B) * B.
           MOVE C TO E.
           DISPLAY E.
           STOP RUN.
