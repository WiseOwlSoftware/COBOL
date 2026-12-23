      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1-p6-constant
      *> rules: [2014-SR-8.8.4.1.1-p6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1: a relation condition of a constant-name against a literal;
      *> evaluated as written and warned, COBOL3146.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KN CONSTANT AS 7.
       PROCEDURE DIVISION.
       MAIN-P.
           IF KN = 7 DISPLAY "Y".
           STOP RUN.
