      *>--- conformance-case
      *> id: 2002-SR-10_2-1-2-control
      *> rules: [2002-SR-10.2-1, 2014-SR-10.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-10_2-1-2: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDEF.
       ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
