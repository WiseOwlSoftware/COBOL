      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-22-minus-inside
      *> rules: [2014-SR-13.18.40.2-22, 2014-SR-13.18.40.5-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR22: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R115.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9-9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
