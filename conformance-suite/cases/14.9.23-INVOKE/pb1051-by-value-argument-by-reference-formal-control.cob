*>--- conformance-case
*> id: pb1051-by-value-argument-by-reference-formal-control
*> rules: [SR-14.9.23.3-5, 2014-GR-9.3.6-L3.5, 2014-SR-14.9.22.2-5,
*>    GR-9.3.6-L3.5]
*> accept: {from: 2014}
*> requires: [A.3-15]
*> source-format: free
*>---
*> The control of pb1051-by-value-argument-by-reference-formal:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051N4K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVN4K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVN4K.
       01 N PIC S9(4) BINARY VALUE 42.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVN4K "NEW" RETURNING O.
           INVOKE O "M" USING BY VALUE N.
           STOP RUN.
       END PROGRAM PB1051N4K.
       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN4K INHERITS FROM BASE.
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
       END CLASS CBVN4K.
