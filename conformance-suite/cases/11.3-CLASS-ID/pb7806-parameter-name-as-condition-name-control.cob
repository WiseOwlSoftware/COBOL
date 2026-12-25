      *>--- conformance-case
      *> id: pb7806-parameter-name-as-condition-name-control
      *> rules: [2002-GR-11.2.3-6, 2014-GR-11.3.3-6, GR-11.3.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of pb7806-parameter-name-as-condition-name: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM PB7806M.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7806C USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
          88 T-A VALUE "A".
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS PB7806C.
