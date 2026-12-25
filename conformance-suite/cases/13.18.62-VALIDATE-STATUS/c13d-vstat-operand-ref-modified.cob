      *>--- conformance-case
      *> id: c13d-vstat-operand-ref-modified
      *> rules: [SR-13.18.62.3-5, 2014-SR-13.18.62.2-5,
      *>     2002-SR-13.16.60.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-operand-ref-modified-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR5: identifier-2 shall not be
      *> reference-modified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D475.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC X(4).
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             A (1:2).
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
