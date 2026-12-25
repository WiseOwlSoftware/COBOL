      *>--- conformance-case
      *> id: pb451-self-sender-factory-method-instance-receiver-control
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb451-self-sender-factory-method-instance-receiver:
      *> the receiver is described with the FACTORY phrase in a factory
      *> method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N5C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N5C "MK".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451N5.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N5C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG".
       END METHOD TAG.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF PB451N5C.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD MK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO".
       END METHOD WHO.
       END OBJECT.
       END CLASS PB451N5C.
