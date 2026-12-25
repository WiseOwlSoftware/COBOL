      *>--- conformance-case
      *> id: g2-exit-method-in-global-declarative-ok
      *> rules: [2002-SR-14.8.13.2-2, 2014-SR-14.9.13.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2-exit-method-in-global-declarative:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2EXN2C-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
       DECLARATIVES.
       DM SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DM-P.
           EXIT METHOD.
       END DECLARATIVES.
       MM SECTION.
       MM1.
           MOVE "GOOD" TO LR.
           EXIT METHOD.
       END METHOD GETV.
       END OBJECT.
       END CLASS G2EXN2C-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN2CD-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2EXN2C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2EXN2C-C.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2EXN2C-C "NEW" RETURNING O.
           INVOKE O "GETV" RETURNING W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM G2EXN2CD-C.
