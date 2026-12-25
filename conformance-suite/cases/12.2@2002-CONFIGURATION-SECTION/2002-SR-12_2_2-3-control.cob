      *>--- conformance-case
      *> id: 2002-SR-12_2_2-3-control
      *> rules: [2002-SR-12.2.2-3, 2014-SR-12.3.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_2_2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. TESTCLSK.
       FACTORY.
       END FACTORY.
       END CLASS TESTCLSK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTCLSMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM TESTCLSMK.
