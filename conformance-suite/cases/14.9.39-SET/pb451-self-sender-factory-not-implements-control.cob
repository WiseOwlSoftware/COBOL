      *>--- conformance-case
      *> id: pb451-self-sender-factory-not-implements-control
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb451-self-sender-factory-not-implements: the
      *> factory definition implements the interface.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N9C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N9C "MK".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451N9.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB451N9I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB451N9I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N9C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB451N9I.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB451N9I.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB451N9I.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD MK.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FPING".
       END METHOD PING.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB451N9I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING".
       END METHOD PING.
       END OBJECT.
       END CLASS PB451N9C.
