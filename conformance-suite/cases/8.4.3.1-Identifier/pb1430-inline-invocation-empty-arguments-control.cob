*>--- conformance-case
*> id: pb1430-inline-invocation-empty-arguments-control
*> rules: [SR-8.4.3.1.3-5, FMT-8.4.3.4.2, 2014-SR-8.4.2.1.2-5,
*>    2014-FMT-8.4.2.4.1, 2002-FMT-8.4.2.4.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1430-inline-invocation-empty-arguments: the invocation has no parentheses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1430NK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1430NKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1430NKC.
       01 W  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1430NKC "NEW" RETURNING A1.
           MOVE A1 :: "GETNAME" TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB1430NK.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1430NKC INHERITS FROM BASE.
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
       END CLASS PB1430NKC.
