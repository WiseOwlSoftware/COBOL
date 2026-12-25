*>--- conformance-case
*> id: pb1051-by-value-literal-alphanumeric-control
*> rules: [SR-14.9.23.3-16, 2014-SR-14.9.22.2-16, 2002-SR-14.8.22.2-16]
*> accept: {from: 2002}
*> requires: [A.3-15]
*> source-format: free
*>---
*> The control of
*> pb1051-by-value-literal-alphanumeric:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051N2-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVN2.
       01 N PIC S9(4) BINARY VALUE 42.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVN2 "NEW" RETURNING O.
           INVOKE O "M" USING BY VALUE 42.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1051N2-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC S9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE LN.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN2.
