      *>--- conformance-case
      *> id: pb7983_function_bit_literal_expressions
      *> rules: [SR-8.4.3.2.3-14, SR-8.4.3.11.3-4,
      *>     2002-SR-8.4.2.2.2-12, 2002-SR-8.4.2.11.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. A bit argument of a function whose formal is
      *> BY REFERENCE may be subscripted, and the bit item ADDRESS OF
      *> names subscripted and reference-modified, by arithmetic
      *> expressions of fixed-point numeric literals without
      *> exponentiation (§2002:8.4.2.2.2 SR12 and §2002:8.4.2.11.2 SR3,
      *> §2014:8.4.2.2.2 SR14 and §2014:8.4.2.11.2 SR4, §2023:8.4.3.2.3
      *> SR14 and §2023:8.4.3.11.3 SR4): 4 / 2 and 1.5 + 0.5 are 2, 18
      *> / 2 is 9 and 16 / 2 is 8.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7983HF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       01 R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L RETURNING R.
           MOVE L TO R.
           GOBACK.
       END FUNCTION PB7983HF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7983HF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 W PIC 1(32) USAGE BIT.
       01 P USAGE POINTER.
       01 B BASED.
          05 B8 PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"0" TO U W.
           MOVE B"11110000" TO V (2).
           MOVE B"11001100" TO W (9:8).
           DISPLAY PB7983HF (V (4 / 2)).
           SET P TO ADDRESS OF V (1.5 + 0.5).
           SET ADDRESS OF B TO P.
           DISPLAY B8.
           SET P TO ADDRESS OF W (18 / 2:16 / 2).
           SET ADDRESS OF B TO P.
           DISPLAY B8.
           STOP RUN.
       END PROGRAM PB7983H.
