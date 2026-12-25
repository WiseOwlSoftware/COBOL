*>--- conformance-case
*> id: pb757-invoke-omitted-not-optional-control
*> rules: [GR-14.2.3-3, SR-14.9.23.3-18, 2014-GR-14.2.3-3,
*>    2014-SR-14.9.22.2-18, 2002-SR-14.8.22.2-17]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb757-invoke-omitted-not-optional:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB757N1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB757NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB757NC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB757NC "NEW" RETURNING O.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PB757N1-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB757NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. REQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       PROCEDURE DIVISION USING X.
           DISPLAY X.
       END METHOD REQ.
       END OBJECT.
       END CLASS PB757NC.
