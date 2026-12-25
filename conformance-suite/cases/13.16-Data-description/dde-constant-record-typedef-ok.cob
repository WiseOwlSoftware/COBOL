      *>--- conformance-case
      *> id: dde-constant-record-typedef-ok
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13, SR-13.18.40.3-32,
      *>    2014-SR-13.18.40.2-29]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of dde-constant-record-typedef:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD.
           05  X PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
