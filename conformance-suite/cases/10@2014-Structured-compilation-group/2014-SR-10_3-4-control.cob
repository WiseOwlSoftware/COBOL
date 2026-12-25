      *>--- conformance-case
      *> id: 2014-SR-10_3-4-control
      *> rules: [2002-SR-10.2-2, 2014-SR-10.3-2, 2002-SR-10.2-4,
      *>    2014-SR-10.3-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-10_3-4: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDEP.
       ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
       END PROGRAM ORDEP.
