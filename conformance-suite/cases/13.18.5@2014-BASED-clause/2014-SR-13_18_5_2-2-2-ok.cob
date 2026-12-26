      *>--- conformance-case
      *> id: 2014-SR-13_18_5_2-2-2-ok
      *> rules: [SR-13.18.5.3-2, 2014-SR-13.18.5.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_5_2-2-2: the table of the
      *> group has a fixed number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109G01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G BASED.
          05 T PIC X OCCURS 3.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
