*>--- conformance-case
*> id: pb1430-invocation-operator-spacing-control
*> rules: [FMT-8.4.3.4.2, SR-8.7.4-p1, 2014-SR-8.7.4-p1,
*>    2002-SR-8.7.4-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1430-invocation-operator-spacing:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1430N2-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1430N2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1430N2C.
       01 W  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1430N2C "NEW" RETURNING A1.
    MOVE A1 :: "GETNAME" TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB1430N2-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1430N2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(7).
       PROCEDURE DIVISION RETURNING R.
       MAIN.
           MOVE "ACCOUNT" TO R.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB1430N2C.
