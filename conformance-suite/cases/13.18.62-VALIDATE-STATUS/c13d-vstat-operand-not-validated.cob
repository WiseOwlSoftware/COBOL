      *>--- conformance-case
      *> id: c13d-vstat-operand-not-validated
      *> rules: [SR-13.18.62.3-4, 2014-SR-13.18.62.2-4,
      *>     2002-SR-13.16.60.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-operand-not-validated-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR4: identifier-2 shall be the operand of a
      *> VALIDATE statement or subordinate to such an item. B is
      *> neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D474.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
       01  B PIC 9.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             B.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
