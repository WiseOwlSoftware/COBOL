      *>--- conformance-case
      *> id: c13n2-value-thru-at-non-88-ok
      *> rules: [1985-GR-VI.5.15.5-2, SR-13.18.63.3-33,
      *>    2014-SR-13.18.63.2-28, 2002-SR-13.16.61.2-25]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-thru-at-non-88: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C218B71001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
