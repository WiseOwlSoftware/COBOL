      *>--- conformance-case
      *> id: constant-record-external-of-a-weak-type-ok
      *> rules: [SR-13.16.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of constant-record-external-of-a-weak-type: the
      *> type is strongly typed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ACRW1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF STRONG EXTERNAL.
           05  A PIC X(3) VALUE "ABC".
       01  C CONSTANT RECORD EXTERNAL TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
