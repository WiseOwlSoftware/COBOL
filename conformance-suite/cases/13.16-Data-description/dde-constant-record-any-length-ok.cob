      *>--- conformance-case
      *> id: dde-constant-record-any-length-ok
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of dde-constant-record-any-length:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRAL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD.
           05  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
