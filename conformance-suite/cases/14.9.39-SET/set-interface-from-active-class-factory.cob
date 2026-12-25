      *>--- conformance-case
      *> id: set-interface-from-active-class-factory
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-interface-from-active-class-factory-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR10 c) 1. The sender of the marked SET
      *> statement is described with FACTORY OF ACTIVE-CLASS, and the
      *> factory object of the class does not implement the interface of
      *> the receiver; the objects of the class do.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9C2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P9C2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OY USAGE OBJECT REFERENCE P9C2C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P9C2C "NEW" RETURNING OY.
           INVOKE OY "MK".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM P9C2.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9C2I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9C2I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P9C2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE P9C2I.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FPING".
       END METHOD PING.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS P9C2I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE
               FACTORY OF ACTIVE-CLASS.
       01 IR USAGE OBJECT REFERENCE P9C2I.
       PROCEDURE DIVISION.
       MAIN.
<<         SET IR TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS P9C2C.
