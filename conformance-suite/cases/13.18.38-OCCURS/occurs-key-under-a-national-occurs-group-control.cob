      *>--- conformance-case
      *> id: occurs-key-under-a-national-occurs-group-control
      *> rules: [2002-SR-13.16.36.2-4, 2014-SR-13.18.38.2-4,
      *>    SR-13.18.38.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of occurs-key-under-a-national-occurs-group: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKNATC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
          05 T OCCURS 3 ASCENDING K. 10 G GROUP-USAGE NATIONAL.
                   15 K PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
