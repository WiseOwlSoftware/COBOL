      *>--- conformance-case
      *> id: pb929-set-sr10-factory-sender-not-implementing-control
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb929-set-sr10-factory-sender-not-implementing: the
      *> factory object of the class implements the interface of the
      *> receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9B1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P9B1C
           INTERFACE P9B1I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RI USAGE OBJECT REFERENCE P9B1I.
       01 FF USAGE OBJECT REFERENCE FACTORY OF P9B1C.
       PROCEDURE DIVISION.
       MAIN.
           SET FF TO P9B1C.
           SET RI TO FF.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM P9B1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9B1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9B1I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P9B1C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE P9B1I.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS P9B1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS P9B1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS P9B1C.
