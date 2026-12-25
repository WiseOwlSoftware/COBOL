      *>--- conformance-case
      *> id: pb451-self-sender-instance-method-factory-receiver-control
      *> rules: [SR-14.9.39.3-12, 2002-SR-14.8.35.2-12,
      *>    2014-SR-14.9.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb451-self-sender-instance-method-factory-receiver:
      *> the receiver is described without the FACTORY phrase in an
      *> instance method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB451N6C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N6C "NEW" RETURNING O.
           INVOKE O "MK".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451N6.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N6C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO".
       END METHOD WHO.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB451N6C.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD MK.
       END OBJECT.
       END CLASS PB451N6C.
