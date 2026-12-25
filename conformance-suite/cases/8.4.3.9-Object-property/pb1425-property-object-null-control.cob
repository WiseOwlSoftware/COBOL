*>--- conformance-case
*> id: pb1425-property-object-null-control
*> rules: [SR-8.4.3.9.3-2, FMT-8.4.3.9.2, 2002-SR-8.4.2.9.2-2,
*>    2014-SR-8.4.2.9.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1425-property-object-null:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425NN-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425NC
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1425NC.
       01 W PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1425NC "NEW" RETURNING O
           CONTINUE
            MOVE BAL OF O TO W
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1425NN-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1425NC.
