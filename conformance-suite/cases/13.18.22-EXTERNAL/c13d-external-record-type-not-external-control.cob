      *>--- conformance-case
      *> id: c13d-external-record-type-not-external-control
      *> rules: [SR-13.18.22.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of c13d-external-record-type-not-external: the
      *> same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D518C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG EXTERNAL.
           05 X PIC X.
       01  R TYPE T EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
