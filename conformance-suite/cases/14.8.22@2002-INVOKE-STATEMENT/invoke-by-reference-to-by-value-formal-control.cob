      *>--- conformance-case
      *> id: invoke-by-reference-to-by-value-formal-control
      *> rules: [2002-SR-14.8.22.2-5, SR-14.9.23.3-5,
      *>    2014-SR-14.9.22.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> invoke-by-reference-to-by-value-formal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. IV5RK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. BYV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LV.
       MAIN-PARA.
           CONTINUE.
       END METHOD BYV.
       METHOD-ID. BYR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE LR.
       MAIN-PARA.
           CONTINUE.
       END METHOD BYR.
       END OBJECT.
       END CLASS IV5RK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IV5RP-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IV5RK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IV5RK.
       01 N PIC 9(4) VALUE 1.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE IV5RK "NEW" RETURNING O.
           INVOKE O "BYR" USING BY REFERENCE N.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM IV5RP-C.
