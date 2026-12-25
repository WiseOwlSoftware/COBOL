      *>--- conformance-case
      *> id: c13d-external-strong-group-control
      *> rules: [2014-SR-13.18.22.2-4, 2002-SR-13.16.20.2-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of c13d-external-strong-group: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D517C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05 X PIC X.
       01  R TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
