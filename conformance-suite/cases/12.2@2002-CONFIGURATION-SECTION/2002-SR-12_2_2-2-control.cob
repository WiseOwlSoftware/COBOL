      *>--- conformance-case
      *> id: 2002-SR-12_2_2-2-control
      *> rules: [2002-SR-12.2.2-2, 2014-SR-12.3.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_2_2-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. MINCLSK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS MINCLSK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINCLSMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM MINCLSMK.
