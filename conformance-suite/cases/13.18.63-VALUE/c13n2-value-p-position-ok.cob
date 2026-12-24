      *>--- conformance-case
      *> id: c13n2-value-p-position-ok
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-p-position: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C25C148479.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 99P VALUE 120.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
