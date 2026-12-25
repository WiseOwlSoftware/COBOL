      *>--- conformance-case
      *> id: 2014-SR-13_16_2-1-control
      *> rules: [2014-SR-13.16.2-1, 2014-FMT-13.18.33.1,
      *>    2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5, SR-13.18.33.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_16_2-1: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSLV00C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
