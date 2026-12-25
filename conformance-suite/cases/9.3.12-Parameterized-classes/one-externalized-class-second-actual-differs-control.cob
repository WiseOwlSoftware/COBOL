      *>--- conformance-case
      *> id: one-externalized-class-second-actual-differs-control
      *> rules: [GR-9.3.12-p4, 2002-GR-9.3.12-p4, 2014-GR-9.3.12-p4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of one-externalized-class-second-actual-differs:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCElemK INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS XCElemK.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCElem2K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS XCElem2K.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCBoxK INHERITS BASE USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T
           CLASS U.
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
       END CLASS XCBoxK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCMAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XCElemK
           CLASS XCElem2K
           CLASS XCBoxK
           CLASS FirstBox AS "Shared" EXPANDS XCBoxK
               USING XCElemK XCElemK
           CLASS OtherBox AS "Other" EXPANDS XCBoxK
               USING XCElemK XCElem2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X.
       PROCEDURE DIVISION.
           INVOKE FirstBox "Bump" RETURNING N
           DISPLAY "F " N
           INVOKE OtherBox "Bump" RETURNING N
           DISPLAY "O " N
           STOP RUN.
       END PROGRAM XCMAINPK.
