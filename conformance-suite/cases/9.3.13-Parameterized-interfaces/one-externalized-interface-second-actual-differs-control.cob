      *>--- conformance-case
      *> id: one-externalized-interface-second-actual-differs-control
      *> rules: [GR-9.3.13-p4, 2002-GR-9.3.13-p4, 2014-GR-9.3.13-p4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of one-externalized-interface-second-actual-differs:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. XIElemK INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS XIElemK.
       IDENTIFICATION DIVISION.
       CLASS-ID. XIElem2K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS XIElem2K.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. XIHolderK USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Say AS "Say".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE T.
       01 Q USAGE OBJECT REFERENCE U.
       PROCEDURE DIVISION USING P Q.
       END METHOD Say.
       END INTERFACE XIHolderK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIMAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XIElemK
           CLASS XIElem2K
           INTERFACE XIHolderK
           INTERFACE IA AS "Shared" EXPANDS XIHolderK
               USING XIElemK XIElemK
           INTERFACE IB AS "Other" EXPANDS XIHolderK
               USING XIElemK XIElem2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RA USAGE OBJECT REFERENCE IA.
       01 RB USAGE OBJECT REFERENCE IB.
       PROCEDURE DIVISION.
           SET RA TO NULL
           SET RB TO NULL
           STOP RUN.
       END PROGRAM XIMAINPK.
