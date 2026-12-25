      *>--- conformance-case
      *> id: pb94-value-alphanumeric-on-numeric-ok
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-GR-VI.5.15.4-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb94-value-alphanumeric-on-numeric: the same
      * program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2EAF90182.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE".
           STOP RUN.
