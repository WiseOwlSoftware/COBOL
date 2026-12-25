      *>--- conformance-case
      *> id: c13d-vstat-zero-length-literal
      *> rules: [SR-13.18.62.3-2, 2014-SR-13.18.62.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-vstat-zero-length-literal-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR2: literal-1 shall not be a zero-length
      *> literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D488.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
       01  M PIC X VALIDATE-STATUS
<<             "" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
