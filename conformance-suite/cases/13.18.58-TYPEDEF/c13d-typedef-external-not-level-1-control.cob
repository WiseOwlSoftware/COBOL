      *>--- conformance-case
      *> id: c13d-typedef-external-not-level-1-control
      *> rules: [SR-13.18.58.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of c13d-typedef-external-not-level-1: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D462C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF EXTERNAL PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
