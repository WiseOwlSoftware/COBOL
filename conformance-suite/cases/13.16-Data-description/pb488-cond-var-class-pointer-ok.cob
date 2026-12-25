*>--- conformance-case
*> id: pb488-cond-var-class-pointer-ok
*> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
*>    SR-13.18.60.3-11, GR-8.5.2.1-T2.9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb488-cond-var-class-pointer:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-CLASS-POINTER-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
