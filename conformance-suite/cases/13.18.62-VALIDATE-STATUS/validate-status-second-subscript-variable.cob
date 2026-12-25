      *>--- conformance-case
      *> id: validate-status-second-subscript-variable
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>    2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validate-status-second-operand-and-subscripts-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7a: "Only literal subscripts may be
      *> specified." The first subscript of U is a literal, the second
      *> the data item N. Fails if only the first subscript is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52VST3.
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
<<             U (1 N).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "1" TO REC
           VALIDATE REC
           DISPLAY "DONE"
           STOP RUN.
