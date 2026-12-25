*>--- conformance-case
*> id: pb1551-object-view-initialize-control
*> rules: [SR-8.4.3.5.3-2, 2014-SR-8.4.2.5.2-2,
*>    2002-SR-8.4.2.5.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1551-object-view-initialize:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551VM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1551VC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE U
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1551VM-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551VC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1551VC.
