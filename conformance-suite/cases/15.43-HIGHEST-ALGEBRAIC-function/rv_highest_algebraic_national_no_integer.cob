      *>--- conformance-case
      *> id: rv_highest_algebraic_national_no_integer
      *> rules: [RV-15.43.1-T1.3, 2014-RV-15.39-T1.3, 2002-RV-15.33-T1.3,
      *>    2002-SR-8.4.2.2.2-9, 2014-SR-8.4.2.2.2-11, SR-8.4.3.2.3-11]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The row gives the type of the function, and SR11 of the
      *>    function-identifier, a syntax rule, bars a numeric function
      *>    where an integer operand is required"}
      *> control: integer_function_as_an_argument_of_mod
      *> source-format: fixed
      *>---
      *> §2023:15.43.1 Table 1: HIGHEST-ALGEBRAIC of an argument of type
      *> national is a numeric function. EN is a numeric-edited
      *> item of usage national, and its picture has no decimal places.
      *> §2023:8.4.3.2.3 SR11: "A numeric function shall not be
      *> specified where an integer operand is required, even though a
      *> particular reference of the numeric function might yield an
      *> integer value." Argument-1 of MOD is an integer. The control
      *> has the integer function INTEGER in the place.
      *> Fails if the function is typed by the scale of the picture, or
      *> if the compiler judges the value it computes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNIHINAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 V PIC 9V9 VALUE 2.5.
       01 E PIC Z9.
       01 EN PIC Z9 USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL(
             FUNCTION INTEGER(V))
           COMPUTE R = FUNCTION MOD(
<<           FUNCTION HIGHEST-ALGEBRAIC(EN) 7)
           STOP RUN.
