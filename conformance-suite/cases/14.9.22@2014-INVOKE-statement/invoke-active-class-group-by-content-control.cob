      *>--- conformance-case
      *> id: invoke-active-class-group-by-content-control
      *> rules: [2002-SR-14.8.22.2-13, 2014-SR-14.9.22.2-13,
      *>    SR-14.9.23.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> invoke-active-class-group-by-content:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. IVAK5 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA USAGE OBJECT REFERENCE ACTIVE-CLASS.
          05 TX PIC X(3).
       01 V TYPEDEF STRONG.
          05 VX PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G TYPE T.
       01 P TYPE V.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE SELF "TAKEV" USING BY CONTENT P.
           DISPLAY "DONE".
       END METHOD RUNIT.
       METHOD-ID. TAKEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG TYPE T.
       PROCEDURE DIVISION USING LG.
       MAIN-PARA.
           CONTINUE.
       END METHOD TAKEG.
       METHOD-ID. TAKEV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV TYPE V.
       PROCEDURE DIVISION USING LV.
       MAIN-PARA.
           CONTINUE.
       END METHOD TAKEV.
       END OBJECT.
       END CLASS IVAK5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVAP5-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IVAK5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IVAK5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE IVAK5 "NEW" RETURNING O.
           INVOKE O "RUNIT".
           STOP RUN.
       END PROGRAM IVAP5-C.
