*>--- conformance-case
*> id: pb389-factory-presence-mismatch-control
*> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
*>    2014-GR-13.18.60.3-21, 2002-GR-13.16.58.3-14, GR-13.18.60.4-22]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb389-factory-presence-mismatch: the same
*> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N5K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N5CK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE PB389N5CK.
       01 I USAGE OBJECT REFERENCE PB389N5CK.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB389N5CK "NEW" RETURNING I.
           SET F TO I.
           STOP RUN.
       END PROGRAM PB389N5K.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N5CK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N5CK.
