      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-32-digits-32
      *> rules: [2014-SR-13.18.40.2-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR32: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L127.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(32) LOCALE IS US SIZE IS 40.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
