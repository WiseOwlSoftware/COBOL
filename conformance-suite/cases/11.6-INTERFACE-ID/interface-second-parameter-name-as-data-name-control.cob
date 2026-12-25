      *>--- conformance-case
      *> id: interface-second-parameter-name-as-data-name-control
      *> rules: [2002-GR-11.5.3-4, 2014-GR-11.6.3-4, GR-11.6.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of interface-second-parameter-name-as-data-name:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISPIK USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       PROCEDURE DIVISION.
       METHOD-ID. PUT-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X.
       01 V PIC X.
       PROCEDURE DIVISION USING X.
       END METHOD PUT-IT.
       END INTERFACE ISPIK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ISPPK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ISPPK.
