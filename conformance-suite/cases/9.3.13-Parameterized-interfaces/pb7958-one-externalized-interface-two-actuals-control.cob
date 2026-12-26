      *>--- conformance-case
      *> id: pb7958-one-externalized-interface-two-actuals-control
      *> rules: [GR-9.3.13-p4, 2002-GR-9.3.13-p4, 2014-GR-9.3.13-p4,
      *>    FMT-12.3.8.2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of pb7958-one-externalized-interface-two-actuals:
      *> the same program without the violation.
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
       INTERFACE-ID. HolderK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Say AS "Say".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING P.
       END METHOD Say.
       END INTERFACE HolderK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ElemK
           CLASS Elem2K
           INTERFACE HolderK
           INTERFACE IA AS "Shared" EXPANDS HolderK USING ElemK
           INTERFACE IB AS "Other" EXPANDS HolderK USING Elem2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RA USAGE OBJECT REFERENCE IA.
       01 RB USAGE OBJECT REFERENCE IB.
       PROCEDURE DIVISION.
           SET RA TO NULL
           SET RB TO NULL
           STOP RUN.
       END PROGRAM MAINPK.
