      *>--- conformance-case
      *> id: pb389-only-receiver-subclass-sender-control
      *> rules: [GR-13.18.60.4-22, SR-14.9.39.3-12,
      *>    2014-SR-14.9.35.2-12, 2014-GR-13.18.60.3-21,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb389-only-receiver-subclass-sender: the receiver is
      *> described without the ONLY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N4B
           CLASS PB389N4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BO USAGE OBJECT REFERENCE PB389N4B.
       01 D  USAGE OBJECT REFERENCE PB389N4D.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB389N4D "NEW" RETURNING D.
           SET BO TO D.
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
