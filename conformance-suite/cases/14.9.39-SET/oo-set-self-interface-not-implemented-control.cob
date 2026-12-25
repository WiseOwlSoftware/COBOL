      *>--- conformance-case
      *> id: oo-set-self-interface-not-implemented-control
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of oo-set-self-interface-not-implemented: the instance
      *> definition implements the interface of the receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOSELFN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CSELFN
           INTERFACE ISELFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C USAGE OBJECT REFERENCE CSELFN.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CSELFN "NEW" RETURNING C.
           INVOKE C "GRAB".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM OOSELFN1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISELFN.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE ISELFN.

       IDENTIFICATION DIVISION.
       CLASS-ID. CSELFN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE ISELFN.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS ISELFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE ISELFN.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       METHOD-ID. GRAB.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD GRAB.
       END OBJECT.
       END CLASS CSELFN.
