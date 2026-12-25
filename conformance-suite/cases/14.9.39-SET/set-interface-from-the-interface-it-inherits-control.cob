      *>--- conformance-case
      *> id: set-interface-from-the-interface-it-inherits-control
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-interface-from-the-interface-it-inherits: the
      *> two operands are exchanged, so the interface of the sender
      *> inherits from that of the receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIFMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE SIFI
           INTERFACE SIFJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RI USAGE OBJECT REFERENCE SIFI.
       01 RJ USAGE OBJECT REFERENCE SIFJ.
       PROCEDURE DIVISION.
       MAIN-P.
           SET RI TO RJ.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SIFMAIN.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. SIFI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE SIFI.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. SIFJ INHERITS FROM SIFI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE SIFI.
       PROCEDURE DIVISION.
       END INTERFACE SIFJ.
