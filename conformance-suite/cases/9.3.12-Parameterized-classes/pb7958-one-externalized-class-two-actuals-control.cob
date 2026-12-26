      *>--- conformance-case
      *> id: pb7958-one-externalized-class-two-actuals-control
      *> rules: [GR-9.3.12-p4, 2002-GR-9.3.12-p4, 2014-GR-9.3.12-p4,
      *>    FMT-12.3.8.2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of pb7958-one-externalized-class-two-actuals: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. ElemK INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS ElemK.
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem2K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem2K.
       IDENTIFICATION DIVISION.
       CLASS-ID. BoxK INHERITS BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Bump AS "Bump".
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X.
       PROCEDURE DIVISION RETURNING RES.
           ADD 1 TO CNT
           MOVE CNT TO RES
           GOBACK.
       END METHOD Bump.
       END FACTORY.
       END CLASS BoxK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ElemK
           CLASS Elem2K
           CLASS BoxK
           CLASS FirstBox AS "Shared" EXPANDS BoxK
               USING ElemK
           CLASS OtherBox AS "Other" EXPANDS BoxK
               USING Elem2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X.
       PROCEDURE DIVISION.
           INVOKE FirstBox "Bump" RETURNING N
           DISPLAY "F " N
           INVOKE OtherBox "Bump" RETURNING N
           DISPLAY "O " N
           STOP RUN.
       END PROGRAM MAINPK.
