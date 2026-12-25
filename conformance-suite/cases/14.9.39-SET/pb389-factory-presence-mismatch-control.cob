      *>--- conformance-case
      *> id: pb389-factory-presence-mismatch-control
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2014-GR-13.18.60.3-21, 2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb389-factory-presence-mismatch: neither item is
      *> described with the FACTORY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N5C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE PB389N5C.
       01 I USAGE OBJECT REFERENCE PB389N5C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB389N5C "NEW" RETURNING I.
           SET F TO I.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB389N5.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N5C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N5C.
