      *>--- conformance-case
      *> id: validate-status-second-operand-and-subscripts-control
      *> rules: [SR-13.18.62.3-4, 2014-SR-13.18.62.2-4,
      *>    2002-SR-13.16.60.2-3, SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>    2002-SR-13.16.60.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of validate-status-second-operand-not-validated,
      *> validate-status-more-subscripts-than-occurs-clauses and
      *> validate-status-second-subscript-variable: both items of the
      *> FOR phrase of M1 are subordinate to REC, and T and U have as
      *> many subscripts as OCCURS clauses, all literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52VSTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC 9.
           05  C PIC 9.
           05  T PIC 9 OCCURS 3.
           05  R OCCURS 2.
               10  U PIC 9 OCCURS 3.
       01  B PIC 9.
       01  N PIC 9 VALUE 1.
       01  M1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A
               C.
       01  M2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
               T (1).
       01  M3 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
               U (1 2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "1" TO REC
           VALIDATE REC
           DISPLAY "DONE"
           STOP RUN.
