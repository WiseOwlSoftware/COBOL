      *>--- conformance-case
      *> id: constant-record-blank-when-zero-same-entry-control
      *> rules: [SR-13.16.3-13, 2014-SR-13.16.2-13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of constant-record-blank-when-zero-same-entry: the
      *> entry has no BLANK WHEN ZERO clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRBZSK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
