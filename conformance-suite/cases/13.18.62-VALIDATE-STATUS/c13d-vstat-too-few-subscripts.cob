      *>--- conformance-case
      *> id: c13d-vstat-too-few-subscripts
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>     2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-too-few-subscripts-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7: the number of subscripts of
      *> identifier-2 shall be the number of OCCURS clauses its item
      *> is subject to. T is subject to two and written with one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D469.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05 R OCCURS 2.
              10 T PIC 9 OCCURS 3.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             T (1).
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
