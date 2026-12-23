      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1-p6-fig
      *> rules: [2014-SR-8.8.4.1.1-p6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1: a relation condition of a figurative constant against a figurative constant;
      *> evaluated as written and warned, COBOL3146.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITFIG.
       PROCEDURE DIVISION.
       MAIN-P.
           IF ZERO = ZERO DISPLAY "Y".
           STOP RUN.
