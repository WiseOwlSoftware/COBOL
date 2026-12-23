      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-30-no-z-no-9
      *> rules: [2014-SR-13.18.40.2-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR30: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L123.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +$ LOCALE IS US SIZE IS 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
