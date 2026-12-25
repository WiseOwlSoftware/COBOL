      *>--- conformance-case
      *> id: invoke-typed-reference-method-in-identifier
      *> rules: [2002-SR-14.8.22.2-4, 2014-SR-14.9.22.2-4,
      *>    SR-14.9.23.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-typed-reference-method-in-identifier-control
      *>---
      *> The leg of §2002:14.8.22.2 SR4, §2014:14.9.22.2 SR4,
      *> §2023:14.9.23.3 SR4: the object reference is not universal, so
      *> literal-1 is required; the method-name stands in an
      *> identifier.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IV4LI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. IM1.
       PROCEDURE DIVISION.
       END METHOD IM1.
       END INTERFACE IV4LI.
       IDENTIFICATION DIVISION.
       CLASS-ID. IV4LA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IV4LI.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FACTORY METHOD".
       END METHOD FM1.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IV4LI.
       PROCEDURE DIVISION.
       METHOD-ID. IM1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "INSTANCE METHOD".
       END METHOD IM1.
       METHOD-ID. IM2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SECOND INSTANCE METHOD".
       END METHOD IM2.
       END OBJECT.
       END CLASS IV4LA.
       IDENTIFICATION DIVISION.
       CLASS-ID. IV4LB INHERITS FROM IV4LA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IV4LA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FACT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 F USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET F TO SELF.
           INVOKE F "NEW" RETURNING A.
           DISPLAY "FACT".
       END METHOD FACT.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OWN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OWN".
       END METHOD OWN.
       END OBJECT.
       END CLASS IV4LB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IV4LP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IV4LA
           CLASS IV4LB
           INTERFACE IV4LI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF IV4LA.
       01 O USAGE OBJECT REFERENCE IV4LA.
       01 B USAGE OBJECT REFERENCE IV4LB.
       01 I USAGE OBJECT REFERENCE IV4LI.
       01 X PIC X(3) VALUE "IM1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET F TO IV4LA.
           INVOKE F "NEW" RETURNING O.
           SET I TO O.
           INVOKE IV4LB "NEW" RETURNING B.
<<         INVOKE O X.
           INVOKE IV4LB "FACT".
           INVOKE B "OWN".
           STOP RUN.
       END PROGRAM IV4LP.
