      *>--- conformance-case
      *> id: c13d-occurs-dynamic-in-constant-record-control
      *> rules: [SR-13.18.38.3-33, 2014-SR-13.18.38.2-33]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-dynamic-in-constant-record: the
      *> same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D426C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD.
           05 T PIC X OCCURS 3 VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
