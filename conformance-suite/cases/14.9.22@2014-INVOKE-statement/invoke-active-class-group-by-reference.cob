      *>--- conformance-case
      *> id: invoke-active-class-group-by-reference
      *> rules: [2002-SR-14.8.22.2-13, 2014-SR-14.9.22.2-13,
      *>    SR-14.9.23.3-13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-active-class-group-by-reference-control
      *>---
      *> The leg of §2002:14.8.22.2 SR13, §2014:14.9.22.2 SR13,
      *> §2023:14.9.23.3 SR13: identifier-3 references a group with a
      *> subordinate ACTIVE-CLASS object reference.
       IDENTIFICATION DIVISION.
       CLASS-ID. IVAK3 INHERITS FROM BASE.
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
<<         INVOKE SELF "TAKEG" USING BY REFERENCE G.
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
       END CLASS IVAK3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVAP3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IVAK3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IVAK3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE IVAK3 "NEW" RETURNING O.
           INVOKE O "RUNIT".
           STOP RUN.
       END PROGRAM IVAP3.
