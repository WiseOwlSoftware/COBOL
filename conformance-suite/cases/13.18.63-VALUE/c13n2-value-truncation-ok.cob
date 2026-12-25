      *>--- conformance-case
      *> id: c13n2-value-truncation-ok
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-truncation: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2D8DBCA09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9 VALUE 1.20.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
