      *>--- conformance-case
      *> id: validate-status-second-operand-not-validated
      *> rules: [SR-13.18.62.3-4, 2014-SR-13.18.62.2-4,
      *>    2002-SR-13.16.60.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validate-status-second-operand-and-subscripts-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR4: "The data item referenced by
      *> identifier-2 shall be the operand of a VALIDATE statement, or
      *> shall be subordinate to such an item." The FOR phrase of M1
      *> names two items: A is subordinate to REC, which is validated,
      *> and B, the second, is neither. Fails if only the first item of
      *> the FOR phrase is checked, or if it is enough that one of them
      *> is validated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52VST1.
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
<<             B.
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
