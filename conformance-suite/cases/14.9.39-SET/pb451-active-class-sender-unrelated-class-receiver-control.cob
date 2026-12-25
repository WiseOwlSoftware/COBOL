      *>--- conformance-case
      *> id: pb451-active-class-sender-unrelated-class-receiver-control
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb451-active-class-sender-unrelated-class-receiver:
      *> the receiver is described with the class that contains the
      *> sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451NA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451NAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB451NAC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451NAC "NEW" RETURNING O.
           INVOKE O "MK".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451NA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451NAU.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451NAU.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451NAC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB451NAU.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 R USAGE OBJECT REFERENCE PB451NAC.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
           SET R TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS PB451NAC.
