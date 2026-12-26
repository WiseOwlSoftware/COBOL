      *>--- conformance-case
      *> id: occurs-depending-deeper-in-constant-record-control
      *> rules: [SR-13.18.38.3-19, 2014-SR-13.18.38.2-19]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of occurs-depending-deeper-in-constant-record: the
      *> table has a fixed number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODODEEPK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  C CONSTANT RECORD.
           05 G.
             10 T PIC X OCCURS 3
                 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T (1) T (2)
           STOP RUN.
