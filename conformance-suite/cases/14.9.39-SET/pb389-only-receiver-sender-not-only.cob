      *>--- conformance-case
      *> id: pb389-only-receiver-sender-not-only
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb389-only-receiver-sender-not-only-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR12 a) 1. The receiver of the marked SET
      *> statement is described with the ONLY phrase and the sender is
      *> not; both name the same class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N4B
           CLASS PB389N4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BO USAGE OBJECT REFERENCE PB389N4B ONLY.
       01 D  USAGE OBJECT REFERENCE PB389N4B.
       PROCEDURE DIVISION.
       MAIN.
<<         SET BO TO D.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB389N7.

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
