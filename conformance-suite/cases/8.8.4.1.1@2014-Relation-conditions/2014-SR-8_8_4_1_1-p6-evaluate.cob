      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1-p6-evaluate
      *> rules: [2014-SR-8.8.4.1.1-p6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1: a relation condition of a literal selection subject against a partial expression;
      *> evaluated as written and warned, COBOL3146.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITEVA.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE 1 WHEN > 0 DISPLAY "Y" END-EVALUATE.
           STOP RUN.
