      *>--- conformance-case
      *> id: standard_function_argument_rounded_to_31_digits
      *> rules: [2002-GR-8.8.1.3.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.3: "A standard intermediate data item shall be
      *> rounded to 31 digits" 2) "When a standard intermediate data
      *> item is the argument of a function and there is no equivalent
      *> arithmetic expression defined for the rules of the function".
      *> ACOS has none, and its argument is at most 1 (§2002:15.7.2
      *> AR2); above it, EC-ARGUMENT-FUNCTION exists.
      *>   1 + 4E-31 has 32 digits and is rounded to 1: no exception.
      *>     A compiler that does not round raises it.
      *>   1 + 8E-31 is rounded to 1 + 1E-30, above 1: the exception
      *>     exists. A compiler that truncates to 31 digits, or keeps
      *>     fewer, does not raise it.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDARG31.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ONE  PIC 9 VALUE 1.
       01  T4   PIC V9(31)
                VALUE .0000000000000000000000000000004.
       01  T8   PIC V9(31)
                VALUE .0000000000000000000000000000008.
       01  R    PIC 9V9(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  EC-ARGUMENT-FUNCTION"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           DISPLAY "1 + 4E-31"
           COMPUTE R = FUNCTION ACOS (ONE + T4)
           DISPLAY "1 + 8E-31"
           COMPUTE R = FUNCTION ACOS (ONE + T8)
           DISPLAY "END"
           STOP RUN.
