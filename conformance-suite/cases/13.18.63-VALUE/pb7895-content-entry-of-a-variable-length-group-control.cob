      *>--- conformance-case
      *> id: pb7895-content-entry-of-a-variable-length-group-control
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7895-content-entry-of-a-variable-length-group: the table D
      *> has a fixed number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7895BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          88 VALUE "AB" IS INVALID.
          05 F1 PIC X(2).
          05 D PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
