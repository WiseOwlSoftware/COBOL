      *>--- conformance-case
      *> id: 2002-SR-10_5_2-4-control
      *> rules: [2002-SR-10.5.2-4, 2002-GR-16-p1, 2002-FMT-13.1.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-10_5_2-4:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS1K.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END FACTORY.
       END CLASS CLS1K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S2SR104MK.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
<<     COMMUNICATION SECTION.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S2SR104MK.
