      *>--- conformance-case
      *> id: constant-record-inner-group-blank-when-zero-control
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of constant-record-inner-group-blank-when-zero:
      *> the same program without the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRINNERC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 G.
             10 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
