      *>--- conformance-case
      *> id: pb6237-parameter-name-as-index-name-control
      *> rules: [2002-GR-11.2.3-6, 2014-GR-11.3.3-6, GR-11.3.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of pb6237-parameter-name-as-index-name: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6237M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM P6237M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6237 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 E PIC X OCCURS 3 INDEXED BY T-X.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6237.
