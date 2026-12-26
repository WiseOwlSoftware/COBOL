      *>--- conformance-case
      *> id: function_bit_argument_subscript_expressions
      *> rules: [SR-8.4.3.2.3-14, 2014-SR-8.4.2.2.2-14,
      *>    2002-SR-8.4.2.2.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of function-bit-subscript-not-an-integer and of
      *> function-bit-subscript-literal-and-item.
      *> §2023:8.4.3.2.3 SR14 (§2014:8.4.2.2.2 SR14 a, §2002:8.4.2.2.2
      *> SR12 a): the subscript of a bit argument passed by reference is
      *> an arithmetic expression of numeric literals, and its result is
      *> a positive integer: 4 / 2 is 2, and 1 + 2 is 3.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FBSEKF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FBSEKF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FBSEKM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FBSEKF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  B2 PIC 1(8) USAGE BIT OCCURS 4 TIMES.
       01  I PIC 9 VALUE 2.
       01  R PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"00000001" TO B2 (1)
           MOVE B"00000010" TO B2 (I)
           MOVE B"00000011" TO B2 (3)
           MOVE B"00000100" TO B2 (4)
           MOVE FBSEKF (B2 (4 / 2)) TO R
           DISPLAY R
           MOVE FBSEKF (B2 (1 + 2)) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM FBSEKM.
