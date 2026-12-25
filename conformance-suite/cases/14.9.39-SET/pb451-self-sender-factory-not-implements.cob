      *>--- conformance-case
      *> id: pb451-self-sender-factory-not-implements
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb451-self-sender-factory-not-implements-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR10 d) 1. The marked SET statement stands in a
      *> method of the factory definition, which has no IMPLEMENTS
      *> clause for the interface of the receiver; the instance
      *> definition has one.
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
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB451N9I.
       PROCEDURE DIVISION.
       MAIN.
<<         SET R TO SELF.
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
