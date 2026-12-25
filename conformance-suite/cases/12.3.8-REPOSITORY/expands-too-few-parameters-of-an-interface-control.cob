      *>--- conformance-case
      *> id: expands-too-few-parameters-of-an-interface-control
      *> rules: [GR-12.3.8.4-8, 2014-GR-12.3.7.3-8, 2002-GR-12.2.7.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of expands-too-few-parameters-of-an-interface:
      *> the specifier gives two parameters.
       IDENTIFICATION DIVISION.
       CLASS-ID. FEWIBXK.
       END CLASS FEWIBXK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FEWIPAK USING EL1 EL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EL1
           CLASS EL2.
       END INTERFACE FEWIPAK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEWIMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FEWIBXK
           INTERFACE FEWIPAK
           INTERFACE FEWIXK EXPANDS FEWIPAK USING FEWIBXK FEWIBXK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FEWIMNK.
