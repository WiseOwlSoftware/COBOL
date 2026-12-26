      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-7-control
      *> rules: [2014-GR-12.3.7.3-7, GR-12.3.8.4-7]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-GR-12_3_7_3-7: the USAGE clause names the
      *> interface that is expanded from S021PIF.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S021C.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S021PIF USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE S021PIF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021G7-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021C
           INTERFACE S021PIF
           INTERFACE S021EXP EXPANDS S021PIF USING S021C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S021EXP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
