      *>--- conformance-case
      *> id: c13d-vstat-operand-class-object
      *> rules: [SR-13.18.62.3-6, 2014-SR-13.18.62.2-6,
      *>     2002-SR-13.16.60.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-operand-class-object-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR6: identifier-2 shall not be of class
      *> object. X is an object reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D490.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 A PIC 9.
           05 X USAGE OBJECT REFERENCE.
       01  R TYPE ST.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             X OF R.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
