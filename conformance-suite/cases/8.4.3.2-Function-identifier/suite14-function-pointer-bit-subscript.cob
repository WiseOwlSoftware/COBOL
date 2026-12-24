      *>--- conformance-case
      *> id: suite14-function-pointer-bit-subscript
      *> rules: [2014-SR-8.4.2.2.2-14, SR-8.4.3.2.3-14]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_function_bit_argument_control
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.2.2 SR14 a (§2023:8.4.3.2.3 SR14): the subscripts
      *> of a bit argument passed by reference consist of only
      *> fixed-point numeric literals or arithmetic expressions of them
      *> "and the exponentiation operator is not specified". On the
      *> marked line the function is named by a function-pointer and
      *> the subscript is a data item.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW55BB368.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FW55BB368.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W55BB368.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FW55BB368.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  B2 PIC 1(8) USAGE BIT OCCURS 4 TIMES.
       01  FP USAGE FUNCTION-POINTER TO FW55BB368.
       01  I PIC 9 VALUE 2.
       01  R PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION FW55BB368
           MOVE B"00000001" TO B2 (1)
           MOVE B"00000010" TO B2 (I)
           MOVE B"00000011" TO B2 (3)
           MOVE B"00000100" TO B2 (4)
           MOVE FW55BB368 (B2 (1 + 1)) TO R
           DISPLAY R
<<         MOVE FP (B2 (I)) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM W55BB368.
