      *>--- conformance-case
      *> id: c13d-vstat-nesting-differs
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>     2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-nesting-differs-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7: identifier-2 and the subject shall be
      *> subject to the same number of OCCURS clauses. T is subject to
      *> two and the subject to one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D468.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05 R OCCURS 2.
              10 T PIC 9 OCCURS 3.
       01  UG.
           05 U PIC 9 OCCURS 3.
       01  S.
           05 M PIC X OCCURS 3
              VALIDATE-STATUS "E" WHEN ERROR FOR
<<             T.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC UG
           DISPLAY "OK"
           STOP RUN.
