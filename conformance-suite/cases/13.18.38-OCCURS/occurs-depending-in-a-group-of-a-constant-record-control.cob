      *>--- conformance-case
      *> id: occurs-depending-in-a-group-of-a-constant-record-control
      *> rules: [SR-13.18.38.3-19, 2014-SR-13.18.38.2-19,
      *>     SR-13.18.38.3-23]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of the test of the same name without -control: a
      *> table with a fixed number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCDCGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  C CONSTANT RECORD.
           05 G.
              10 T PIC X OCCURS 3 VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
