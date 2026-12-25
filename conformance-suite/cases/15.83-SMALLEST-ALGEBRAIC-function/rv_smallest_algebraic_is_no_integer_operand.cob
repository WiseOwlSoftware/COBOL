      *>--- conformance-case
      *> id: rv_smallest_algebraic_is_no_integer_operand
      *> rules: [RV-15.83.1-T1.2]
      *> flag: {kind: syntax, at: {from: 2023},
      *>    why: "The row gives the type of the function, and SR11 of the
      *>    function-identifier, a syntax rule, bars a numeric function
      *>    where an integer operand is required"}
      *> control: integer_function_as_an_argument_of_mod
      *> source-format: fixed
      *>---
      *> §2023:15.83.1: SMALLEST-ALGEBRAIC of an argument of type
      *> numeric is a numeric function; V has a decimal place.
      *> §2023:8.4.3.2.3 SR11: "A numeric function shall not be
      *> specified where an integer operand is required, even though a
      *> particular reference of the numeric function might yield an
      *> integer value." Argument-1 of MOD is an integer. The control
      *> has the integer function INTEGER in the place.
      *> Fails if the function is typed integer for such an argument,
      *> or if the compiler judges the value it computes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODINTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9V9 VALUE 9.5.
       01 R PIC 9(6).
       01 RE PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R = FUNCTION MOD (FUNCTION SMALLEST-ALGEBRAIC (V) 7)
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
