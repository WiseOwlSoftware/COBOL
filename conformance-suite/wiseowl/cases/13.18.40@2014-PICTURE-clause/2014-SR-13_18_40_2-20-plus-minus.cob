      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-20-plus-minus
      *> rules: [2014-SR-13.18.40.2-20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR20: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R109.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +99-.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
