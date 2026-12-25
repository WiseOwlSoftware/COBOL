*>--- conformance-case
*> id: pb488-cond-var-class-object-ok
*> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
*>    SR-13.18.60.3-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb488-cond-var-class-object:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-CLASS-OBJECT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
