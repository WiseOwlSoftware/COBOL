      *>--- conformance-case
      *> id: g2-exit-method-in-global-declarative
      *> rules: [2002-SR-14.8.13.2-2, 2014-SR-14.9.13.2-2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2-exit-method-in-global-declarative-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR2 (§2002:14.8.13.2 SR2): the EXIT statement
      *> shall not be specified in a declarative procedure whose USE
      *> statement has the GLOBAL phrase. The control is the same
      *> program without GLOBAL. Fails if EXIT METHOD on the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2EXN2C INHERITS FROM BASE.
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
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DM-P.
<<         EXIT METHOD.
       END DECLARATIVES.
       MM SECTION.
       MM1.
           MOVE "GOOD" TO LR.
           EXIT METHOD.
       END METHOD GETV.
       END OBJECT.
       END CLASS G2EXN2C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN2CD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2EXN2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2EXN2C.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2EXN2C "NEW" RETURNING O.
           INVOKE O "GETV" RETURNING W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM G2EXN2CD.
