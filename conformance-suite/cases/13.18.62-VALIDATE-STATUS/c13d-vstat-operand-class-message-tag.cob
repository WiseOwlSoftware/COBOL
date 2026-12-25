      *>--- conformance-case
      *> id: c13d-vstat-operand-class-message-tag
      *> rules: [SR-13.18.62.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13d-vstat-operand-class-message-tag-control
      *> requires: [A.3-4, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR6: identifier-2 shall not be of class
      *> message-tag. X is a message-tag item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D470.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 A PIC 9.
           05 X USAGE MESSAGE-TAG.
       01  R TYPE ST.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             X OF R.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
