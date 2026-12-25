      *>--- conformance-case
      *> id: c13d-occurs-key-class-message-tag-control
      *> rules: [SR-13.18.38.3-8]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-key-class-message-tag: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D434C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 T OCCURS 3 ASCENDING KEY IS J.
              10 K USAGE MESSAGE-TAG.
              10 J PIC X.
       01  R TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
