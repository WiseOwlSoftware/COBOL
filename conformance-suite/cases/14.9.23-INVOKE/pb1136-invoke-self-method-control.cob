*>--- conformance-case
*> id: pb1136-invoke-self-method-control
*> rules: [SR-14.9.23.3-4, 2014-SR-14.9.22.2-4, 2002-SR-14.8.22.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1136-invoke-self-method:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N5-C.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1136N5-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136C5 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SELF "WORK".
       END METHOD WORK.
       END OBJECT.
       END CLASS PB1136C5.
