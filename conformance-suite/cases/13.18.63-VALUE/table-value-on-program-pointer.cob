      *>--- conformance-case
      *> id: table-value-on-program-pointer
      *> rules: [SR-13.18.63.3-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: table-value-on-program-pointer-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR9: "The VALUE clause shall not be specified
      *> if a USAGE clause with a phrase of FUNCTION-POINTER,
      *> MESSAGE-TAG, OBJECT-REFERENCE, or PROGRAM-POINTER is also
      *> specified." The rule is one of all formats. Here format 2, a
      *> table of program-pointers. No literal is of the class of a
      *> pointer, so no program breaks this rule alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT TYPEDEF STRONG.
<<       05 P1 USAGE PROGRAM-POINTER OCCURS 2 VALUES "A" FROM (1).
       01  G1 TYPE PT.
       PROCEDURE DIVISION.
       MAIN-P.
           IF P1 (1) = NULL AND P1 (2) = NULL DISPLAY "NULL".
           STOP RUN.
