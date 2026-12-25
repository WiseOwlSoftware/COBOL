      *>--- conformance-case
      *> id: usage-index-passed-to-a-user-function
      *> rules: [2002-SR-13.16.58.2-9, 2014-SR-13.18.60.2-10,
      *>    SR-13.18.60.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_integer_passed_to_a_user_function
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> IX is an index data item written as the argument of a
      *> user-defined function. The list of the rule names the argument
      *> of an intrinsic function, and no other function argument.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C5XFN9.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A USAGE INDEX.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
       P1.
           MOVE 1 TO R.
       END FUNCTION C5XFN9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XPG9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C5XFN9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       01 N PIC X.
       01 TB.
          05 E PIC X OCCURS 3 INDEXED BY I1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET I1 TO 1
           SET IX TO I1
<<         MOVE C5XFN9(IX) TO N
           DISPLAY N
           STOP RUN.
       END PROGRAM C5XPG9.
