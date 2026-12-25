      *>--- conformance-case
      *> id: pb7813-final-method-of-same-signature-control
      *> rules: [2002-SR-11.6.2-3, 2014-SR-11.7.2-3, SR-11.7.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb7813-final-method-of-same-signature: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6AK INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q6AK.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6IK INHERITS Q6AK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6AK.
       END CLASS Q6IK.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6SK INHERITS Q6IK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6IK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "S-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q6SK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ6SK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6SK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE Q6SK.
       PROCEDURE DIVISION.
           INVOKE Q6SK "NEW" RETURNING O
           STOP RUN.
       END PROGRAM PBQ6SK.
