      *>--- conformance-case
      *> id: dde-constant-record-synchronized-ok
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> accept: {from: 2014}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of dde-constant-record-synchronized:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD.
           05  X PIC 9(4) BINARY VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
