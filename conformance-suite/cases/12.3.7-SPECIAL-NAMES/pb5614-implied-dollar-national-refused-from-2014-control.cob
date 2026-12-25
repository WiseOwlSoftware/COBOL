      *>--- conformance-case
      *> id: pb5614-implied-dollar-national-refused-from-2014-control
      *> rules: [SR-12.3.7.3-25, SR-12.3.7.3-28,
      *>    2014-SR-12.3.6.2-25, 2014-SR-12.3.6.2-28]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5614-implied-dollar-national-refused-from-2014: the item
      *> with the symbol $ of the implied clause has usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC5 PIC $9.99 USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.25 TO NC5
           DISPLAY NC5
           STOP RUN.
