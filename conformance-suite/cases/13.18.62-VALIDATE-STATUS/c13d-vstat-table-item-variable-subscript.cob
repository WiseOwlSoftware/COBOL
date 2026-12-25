      *>--- conformance-case
      *> id: c13d-vstat-table-item-variable-subscript
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>     2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-table-item-variable-subscript-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7 a): only literal subscripts may be
      *> specified for identifier-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D481.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
           05 T PIC 9 OCCURS 3.
       01  N PIC 9 VALUE 1.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             T (N).
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
