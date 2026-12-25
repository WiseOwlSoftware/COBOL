      *>--- conformance-case
      *> id: pb389-only-receiver-subclass-sender
      *> rules: [GR-13.18.60.4-22, SR-14.9.39.3-12,
      *>    2014-SR-14.9.35.2-12, 2014-GR-13.18.60.3-21,
      *>    2002-SR-14.8.35.2-12, 2002-GR-13.16.58.3-14]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the violation is
      *>    in the words the source writes"}
      *> control: pb389-only-receiver-subclass-sender-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR12 a) 1. The receiver and the sender of the
      *> marked SET statement are both described with the ONLY phrase,
      *> and the sender names a subclass of the class the receiver
      *> names, not the same class. By §2023:13.18.60.4 GR22 an ONLY
      *> reference holds an object of the class it names and of no
      *> subclass.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N4B
           CLASS PB389N4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BO USAGE OBJECT REFERENCE PB389N4B ONLY.
       01 D  USAGE OBJECT REFERENCE PB389N4D
               ONLY.
       PROCEDURE DIVISION.
       MAIN.
<<         SET BO TO D.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB389N4.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N4B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N4B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N4D INHERITS FROM PB389N4B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N4B.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N4D.
