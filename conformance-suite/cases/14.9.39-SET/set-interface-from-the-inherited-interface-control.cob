      *>--- conformance-case
      *> id: set-interface-from-the-inherited-interface-control
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-interface-from-the-inherited-interface: the
      *> interface of the sender inherits from that of the receiver.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SETIFI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE SETIFI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SETIFJ INHERITS FROM SETIFI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE SETIFI.
       PROCEDURE DIVISION.
       END INTERFACE SETIFJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIFR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE SETIFI
           INTERFACE SETIFJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RI USAGE OBJECT REFERENCE SETIFI.
       01 RJ USAGE OBJECT REFERENCE SETIFJ.
       PROCEDURE DIVISION.
       MAIN-P.
           SET RI TO RJ
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM SETIFR.
