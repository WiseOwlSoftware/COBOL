      *>--- conformance-case
      *> id: suite14-function-bit-floating-literal
      *> rules: [2014-SR-8.4.2.2.2-14]
      *> flag: {kind: syntax, at: [2014]}
      *> control: suite14_function_bit_argument_control
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.2.2 SR14 a: the subscripts of a bit argument
      *> passed by reference consist of only fixed-point numeric
      *> literals or arithmetic expressions of them "and the
      *> exponentiation operator is not specified". On the marked line
      *> one operand is a floating-point literal. The 2023 text asks
      *> for numeric literals of any form.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW3D5ADC2.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FW3D5ADC2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W3D5ADC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FW3D5ADC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  B2 PIC 1(8) USAGE BIT OCCURS 4 TIMES.
       01  FP USAGE FUNCTION-POINTER TO FW3D5ADC2.
       01  I PIC 9 VALUE 2.
       01  R PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION FW3D5ADC2
           MOVE B"00000001" TO B2 (1)
           MOVE B"00000010" TO B2 (I)
           MOVE B"00000011" TO B2 (3)
           MOVE B"00000100" TO B2 (4)
<<         MOVE FW3D5ADC2 (B2 (1 + 1.0E0)) TO R
           DISPLAY R
           MOVE FP (B2 (2 * 2 - 1)) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM W3D5ADC2.
