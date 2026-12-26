      *>--- conformance-case
      *> id: function-bit-subscript-literal-and-item
      *> rules: [SR-8.4.3.2.3-14, 2014-SR-8.4.2.2.2-14,
      *>    2002-SR-8.4.2.2.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: function_bit_argument_subscript_expressions
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR14 (§2014:8.4.2.2.2 SR14 a, §2002:8.4.2.2.2
      *> SR12 a): subscripting of a bit argument whose formal parameter
      *> is passed by reference consists of only literals or arithmetic
      *> expressions "in which all operands are" numeric literals. In 1
      *> + I one operand is a literal and the other a data item. Its
      *> value 2 gives an element that is there and aligned.
      *> Fails if a subscript that is only an identifier is refused, and
      *> an expression is accepted without a look at each operand.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FBSEVF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FBSEVF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FBSEVM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FBSEVF.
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
           MOVE FBSEVF (B2 (4 / 2)) TO R
           DISPLAY R
<<         MOVE FBSEVF (B2 (1 + I)) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM FBSEVM.
