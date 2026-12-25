      *>--- conformance-case
      *> id: set-interface-from-the-inherited-interface
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-interface-from-the-inherited-interface-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR10 (§2014:14.9.35.2 SR10, §2002:14.8.35.2
      *> SR10) a): the receiver is described with the interface SETIFJ,
      *> so the sender shall be "an object reference described with an
      *> interface-name that identifies int-1 or an interface
      *> inheriting from int-1". The sender of the marked statement is
      *> described with SETIFI, from which SETIFJ inherits: the reverse
      *> direction. Fails if any two interfaces that inheritance
      *> relates are taken.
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
<<         SET RJ TO RI
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM SETIFR.
