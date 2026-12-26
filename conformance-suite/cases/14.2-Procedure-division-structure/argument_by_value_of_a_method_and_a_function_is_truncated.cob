      *>--- conformance-case
      *> id: argument_by_value_of_a_method_and_a_function_is_truncated
      *> rules: [2002-GR-14.1.3-10, 2014-GR-14.2.3-10, GR-14.2.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.1.3 GR10 (§2014:14.2.3 GR10, §2023:14.2.3 GR10): of an
      *> argument passed by value, "The allocated record is a data item
      *> of the same description as the formal parameter", and the
      *> argument is the sending operand of "a COMPUTE statement
      *> without the ROUNDED phrase" when that is numeric. The rule is
      *> one for programs, methods and functions. 12.99 reaches a
      *> formal of three integer positions as 12, in a method and in a
      *> function, and the argument itself does not change.
      *> Fails if the argument of an INVOKE statement or of a function
      *> reference is rounded (13), or read by its own description.
       IDENTIFICATION DIVISION.
       CLASS-ID. BYVMETC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC 9(3).
       01  R PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE L RETURNING R.
       M-P.
           MOVE L TO R.
       END METHOD TAKE-IT.
       END FACTORY.
       END CLASS BYVMETC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BYVFUNC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC 9(3).
       01  R PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE L RETURNING R.
       F-P.
           MOVE L TO R
           GOBACK.
       END FUNCTION BYVFUNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYVMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BYVMETC
           FUNCTION BYVFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99V99 VALUE 12.99.
       01  R PIC 9(3) VALUE 0.
       01  R-E PIC ZZ9.
       01  A-E PIC Z9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE BYVMETC "TAKE-IT" USING BY VALUE A RETURNING R
           MOVE R TO R-E
           DISPLAY "METHOD " R-E
           MOVE FUNCTION BYVFUNC (A) TO R
           MOVE R TO R-E
           DISPLAY "FUNCTION " R-E
           MOVE A TO A-E
           DISPLAY "ARGUMENT " A-E
           STOP RUN.
       END PROGRAM BYVMAIN.
