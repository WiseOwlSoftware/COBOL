      *>--- conformance-case
      *> id: pb7811-override-group-parameter-control
      *> rules: [2014-SR-11.7.2-3, SR-11.7.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb7811-override-group-parameter: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. S7AK INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS S7AK.
       IDENTIFICATION DIVISION.
       CLASS-ID. S7BK INHERITS S7AK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S7AK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "B-M".
       END METHOD M.
       END OBJECT.
       END CLASS S7BK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7AMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S7AMK.
