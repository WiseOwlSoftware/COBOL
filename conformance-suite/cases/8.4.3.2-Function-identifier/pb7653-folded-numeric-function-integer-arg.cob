      *>--- conformance-case
      *> id: pb7653-folded-numeric-function-integer-arg
      *> rules: [SR-8.4.3.2.3-11, RV-15.43.1-T1.1, 2014-RV-15.39-T1.1,
      *>    2002-RV-15.33-T1.1, 2002-SR-8.4.2.2.2-9, 2014-SR-8.4.2.2.2-11]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The row gives the type of the function, and SR11 of the
      *>    function-identifier, a syntax rule, bars a numeric function
      *>    where an integer operand is required"}
      *> control: integer_function_as_an_argument_of_mod
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR11: "A numeric function shall not be
      *> specified where an integer operand is required, even though a
      *> particular reference of the numeric function might yield an
      *> integer value" (§2002:8.4.2.2.2 SR9 at 2002). HIGHEST-ALGEBRAIC
      *> of the numeric-edited item E is a numeric function (§2023:15.43
      *> Table 1 row 1, Alphanumeric | Numeric), and MOD's argument-1
      *> shall be an integer. A refusal at 2002, 2014 and 2023: the
      *> value the function returns is the integer 99, which a compiler
      *> can compute at translation, and a compiler that judges that
      *> value and accepts the program fails (kb/Work PB7653). The
      *> control has the integer function INTEGER in the place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7653M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC Z9.
       01 R PIC 9(6).
       PROCEDURE DIVISION.
           COMPUTE R =
<<           FUNCTION MOD (FUNCTION HIGHEST-ALGEBRAIC (E) 7)
           DISPLAY R
           STOP RUN.
