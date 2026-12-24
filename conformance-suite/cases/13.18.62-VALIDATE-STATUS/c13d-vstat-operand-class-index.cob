      *>--- conformance-case
      *> id: c13d-vstat-operand-class-index
      *> rules: [SR-13.18.62.3-6, 2014-SR-13.18.62.2-6,
      *>     2002-SR-13.16.60.2-5, SR-13.18.62.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-operand-class-index-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR6: identifier-2 shall not be of class
      *> index, message-tag, object or pointer. X is an index data
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D476.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
           05 X USAGE INDEX.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             X.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
