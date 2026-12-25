      *>--- conformance-case
      *> id: usage_integer_passed_to_a_user_function
      *> rules: [2002-SR-13.16.58.2-9, 2014-SR-13.18.60.2-10,
      *>    SR-13.18.60.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> The control of usage-index-passed-to-a-user-function: the same
      *> program with the violation removed (the argument and its
      *> formal parameter are integer items).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C5XFN9.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
       P1.
           MOVE 1 TO R.
       END FUNCTION C5XFN9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C225.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C5XFN9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX PIC 9(4) VALUE 1.
       01 N PIC X.
       01 TB.
          05 E PIC X OCCURS 3 INDEXED BY I1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET I1 TO 1
           SET IX TO I1
           MOVE C5XFN9(IX) TO N
           DISPLAY N
           STOP RUN.
       END PROGRAM C5C225.
