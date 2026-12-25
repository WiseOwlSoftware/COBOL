      *>--- conformance-case
      *> id: invoke-by-reference-to-by-value-formal
      *> rules: [2002-SR-14.8.22.2-5, SR-14.9.23.3-5,
      *>    2014-SR-14.9.22.2-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-by-reference-to-by-value-formal-control
      *>---
      *> The leg of §2002:14.8.22.2 SR5, §2023:14.9.23.3 SR5,
      *> §2014:14.9.22.2 SR5: a) a BY REFERENCE argument, whose formal
      *> parameter is specified BY VALUE.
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
       PROGRAM-ID. IV5RP.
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
<<         INVOKE O "BYV" USING BY REFERENCE N.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM IV5RP.
