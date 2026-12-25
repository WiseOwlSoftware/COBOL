      *>--- conformance-case
      *> id: set-interface-from-the-interface-it-inherits
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-interface-from-the-interface-it-inherits-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR10 a): the sender of a receiver described with
      *> the interface int-1 may be "an object reference described with
      *> an interface-name that identifies int-1 or an interface
      *> inheriting from int-1". Int-1 is SIFJ, which INHERITS FROM SIFI,
      *> and the sender RI is described with SIFI: the relation holds
      *> only in the other direction. Fails if two interfaces related by
      *> inheritance are accepted in either order.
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
<<         SET RJ TO RI.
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
