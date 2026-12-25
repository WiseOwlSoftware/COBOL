*>--- conformance-case
*> id: pb1136-invoke-class-name-identifier-2-control
*> rules: [SR-14.9.23.3-3, SR-14.9.23.3-7, 2014-SR-14.9.22.2-7,
*>    2014-SR-14.9.22.2-3, 2002-SR-14.8.22.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1136-invoke-class-name-identifier-2:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N2-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1136C2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MA PIC X(5) VALUE "GREET".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1136C2 "GREET".
           STOP RUN.
       END PROGRAM PB1136N2-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136C2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HI".
       END METHOD GREET.
       END FACTORY.
       END CLASS PB1136C2.
