      *>--- conformance-case
      *> id: function-bit-subscript-not-an-integer
      *> rules: [SR-8.4.3.2.3-14]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: function_bit_argument_subscript_expressions
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR14: subscripting of a bit argument whose
      *> formal parameter is passed by reference consists "of only
      *> numeric literals or arithmetic expressions whose result is a
      *> positive integer, in which all operands are numeric literals".
      *> The result of 5 / 2 is 2.5: positive, and not an integer. Every
      *> operand is a literal.
      *> Fails if only a result below 1 is refused, or if the result is
      *> truncated to an integer before it is looked at.
      *> The editions 2002 and 2014 have no such words on the result.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FBSEQF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FBSEQF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FBSEQM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FBSEQF.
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
<<         MOVE FBSEQF (B2 (5 / 2)) TO R
           DISPLAY R
           MOVE FBSEQF (B2 (1 + 2)) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM FBSEQM.
