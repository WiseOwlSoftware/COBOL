      *>--- conformance-case
      *> id: validate-status-more-subscripts-than-occurs-clauses
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>    2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validate-status-second-operand-and-subscripts-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7a: "The number of subscripts shall be the
      *> same as the number of nested OCCURS clauses to which the data
      *> item referenced by identifier-2 is subject." T is subject to
      *> one OCCURS clause and has two subscripts. Fails if only too
      *> few subscripts are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52VST2.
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
<<             T (1 1).
       01  M3 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
               U (1 2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "1" TO REC
           VALIDATE REC
           DISPLAY "DONE"
           STOP RUN.
