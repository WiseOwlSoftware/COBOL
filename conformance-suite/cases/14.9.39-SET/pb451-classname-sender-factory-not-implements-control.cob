      *>--- conformance-case
      *> id: pb451-classname-sender-factory-not-implements-control
      *> rules: [SR-14.9.39.3-11, 2014-SR-14.9.35.2-11,
      *>    2002-SR-14.8.35.2-11, 2002-GR-11.3.3-2, 2014-GR-11.4.3-2,
      *>    GR-11.4.4-2, 2002-SR-14.8.35.2-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb451-classname-sender-factory-not-implements: the
      *> factory object of the class implements the interface of the
      *> receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB451N1I
           CLASS PB451N1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB451N1I.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO PB451N1C.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451N1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB451N1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB451N1I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N1C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB451N1I.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB451N1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB451N1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING".
       END METHOD PING.
       END OBJECT.
       END CLASS PB451N1C.
