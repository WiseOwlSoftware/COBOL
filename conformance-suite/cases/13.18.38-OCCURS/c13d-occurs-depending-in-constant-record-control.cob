      *>--- conformance-case
      *> id: c13d-occurs-depending-in-constant-record-control
      *> rules: [SR-13.18.38.3-19, 2014-SR-13.18.38.2-19,
      *>     SR-13.18.38.3-23]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-depending-in-constant-record: the
      *> same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D420C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  C CONSTANT RECORD.
           05 T PIC X OCCURS 3 VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
