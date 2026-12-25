      *>--- conformance-case
      *> id: l1-tan-two-arguments-control
      *> rules: [FMT-15.89.2, AR-15.3-p1, 2014-AR-15.3-p1,
      *>    2002-AR-15.2-p1, RV-15.6-T21.83, 2014-RV-15.6-T22.76,
      *>    2014-FMT-15.82.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of l1-tan-two-arguments: the reference has the one
      *> argument of the format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TANARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TAN(1).
           DISPLAY "DONE".
           STOP RUN.
