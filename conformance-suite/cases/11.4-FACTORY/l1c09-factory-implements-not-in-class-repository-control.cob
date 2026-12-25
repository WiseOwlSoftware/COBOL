      *>--- conformance-case
      *> id: l1c09-factory-implements-not-in-class-repository-control
      *> rules: [SR-11.4.3-1, 2014-SR-11.4.2-1, 2002-SR-11.3.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c09-factory-implements-not-in-class-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09PK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C09KK
           INTERFACE L1C09IK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE L1C09KK "SPEAK".
           STOP RUN.
       END PROGRAM L1C09PK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C09IK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1C09IK.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C09KK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C09IK.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS L1C09IK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY SPEAKS".
       END METHOD SPEAK.
       END FACTORY.
       END CLASS L1C09KK.
