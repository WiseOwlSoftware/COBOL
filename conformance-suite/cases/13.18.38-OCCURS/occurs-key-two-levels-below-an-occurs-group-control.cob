      *>--- conformance-case
      *> id: occurs-key-two-levels-below-an-occurs-group-control
      *> rules: [SR-13.18.38.3-4, 2014-SR-13.18.38.2-4,
      *>     2002-SR-13.16.36.2-4, 1985-SR-VI.5.8.3-12]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of occurs-key-two-levels-below-an-occurs-group:
      *> the same program without the OCCURS clause of G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCK2LGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T OCCURS 3 ASCENDING KEY K. 10 G. 15 H.
                    20 K PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
