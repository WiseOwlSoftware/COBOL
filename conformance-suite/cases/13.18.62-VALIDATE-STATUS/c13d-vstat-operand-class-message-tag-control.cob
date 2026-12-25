      *>--- conformance-case
      *> id: c13d-vstat-operand-class-message-tag-control
      *> rules: [SR-13.18.62.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-operand-class-message-tag: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D470C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 A PIC 9.
           05 X USAGE MESSAGE-TAG.
       01  R TYPE ST.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
               A OF R.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
