      *>--- conformance-case
      *> id: pb7983_invoke_bit_literal_expressions
      *> rules: [SR-14.9.23.3-12, 2002-SR-14.8.22.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. A bit argument of INVOKE BY REFERENCE and its
      *> returned item may be subscripted by arithmetic expressions of
      *> fixed-point numeric literals without exponentiation
      *> (§2002:14.8.22.2 SR12, §2014:14.9.22.2 SR12, §2023:14.9.23.3
      *> SR12): 4 / 2 and 1.5 + 0.5 are 2, 6 / 2 and 4.5 - 1.5 are 3.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7983GC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       01 R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L RETURNING R.
           DISPLAY L.
           MOVE B"01010101" TO R.
           GOBACK.
       END METHOD M1.
       END FACTORY.
       END CLASS PB7983GC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7983GC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 W PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"0" TO U.
           MOVE B"11110000" TO V (2).
           INVOKE PB7983GC "M1" USING V (4 / 2)
               RETURNING V (6 / 2).
           DISPLAY V (3).
           INVOKE PB7983GC "M1" USING V (4.5 - 1.5)
               RETURNING V (1.5 + 0.5).
           DISPLAY V (2).
           STOP RUN.
       END PROGRAM PB7983G.
