*>--- conformance-case
*> id: pb1051-inline-by-value-formal-alphanumeric-control
*> rules: [SR-8.4.3.4.3-3, 2014-SR-8.4.2.4.2-3,
*>    2002-SR-8.4.2.4.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1051-inline-by-value-formal-alphanumeric: the argument
*> is a numeric item. TWICE returns 4 * 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051C8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVC8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVC8.
       01 X PIC X(4) VALUE "ABCD".
       01 N PIC S9(4) VALUE 4.
       01 TOT PIC S9(6).
       01 E PIC -(3)9.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVC8 "NEW" RETURNING O.
           MOVE O :: "TWICE" (N) TO TOT.
           MOVE TOT TO E.
           DISPLAY E.
           STOP RUN.
       END PROGRAM PB1051C8.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVC8 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       01 R PIC S9(6).
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
           COMPUTE R = A * 2.
       END METHOD TWICE.
       END OBJECT.
       END CLASS CBVC8.
