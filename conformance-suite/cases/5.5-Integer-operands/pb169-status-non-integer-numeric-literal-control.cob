      *>--- conformance-case
      *> id: pb169-status-non-integer-numeric-literal-control
      *> rules: [SR-5.5-2, SR-14.9.42.3-3, 2014-SR-5.5-2,
      *>    2014-SR-14.9.38.2-3, 2002-SR-14.8.38.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb169-status-non-integer-numeric-literal: the
      *> numeric literal is an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB169N2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
           STOP RUN WITH NORMAL STATUS 0.
