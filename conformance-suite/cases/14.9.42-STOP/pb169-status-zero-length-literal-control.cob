      *>--- conformance-case
      *> id: pb169-status-zero-length-literal-control
      *> rules: [SR-14.9.42.3-4, 2014-SR-14.9.38.2-4, 2014-SR-14.9.38.2-3, SR-14.9.42.3-3,
      *>    2002-SR-14.8.38.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb169-status-zero-length-literal: the literal is not
      *> of zero length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB169N1.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
           STOP RUN WITH NORMAL STATUS "OK".
