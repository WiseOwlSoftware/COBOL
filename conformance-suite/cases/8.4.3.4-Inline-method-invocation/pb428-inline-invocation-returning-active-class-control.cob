*>--- conformance-case
*> id: pb428-inline-invocation-returning-active-class-control
*> rules: [SR-8.4.3.4.3-4, SR-14.9.25.3-3, 2014-SR-8.4.2.4.2-4]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of
*> pb428-inline-invocation-returning-active-class:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB428N4-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB428N4C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB428N4C.
       01 W   USAGE OBJECT REFERENCE PB428N4C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB428N4C "NEW" RETURNING OBJ.
           SET W TO OBJ :: "CLONEME".
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB428N4-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB428N4C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. CLONEME.
       DATA DIVISION.
       LINKAGE SECTION.
01 LK-OBJ USAGE OBJECT REFERENCE PB428N4C.
       PROCEDURE DIVISION RETURNING LK-OBJ.
       MAIN.
           SET LK-OBJ TO SELF.
       END METHOD CLONEME.
       END OBJECT.
       END CLASS PB428N4C.
