*>--- conformance-case
*> id: invoke-alphanumeric-for-by-value-formal
*> rules: [SR-14.9.23.3-15, 2014-SR-14.9.22.2-15,
*>    2002-SR-14.8.22.2-15]
*> requires: [A.3-15]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1051-by-value-argument-alphanumeric-control
*>---
*> §2023:14.9.23.3 SR15 (§2002:14.8.22.2 SR15, §2014:14.9.22.2 SR15): "If identifier-5 or its
*> corresponding formal parameter is specified with the BY VALUE phrase", identifier-5 shall be of one
*> of the classes named there. X is alphanumeric and stands without a phrase; its formal parameter is
*> BY VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVBVF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVBVFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE INVBVFC.
       01 N PIC S9(4) BINARY VALUE 42.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE INVBVFC "NEW" RETURNING O.
           INVOKE O "M" USING X.  *> <<
           STOP RUN.
       END PROGRAM INVBVF.

       IDENTIFICATION DIVISION.
       CLASS-ID. INVBVFC INHERITS FROM BASE.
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
       END CLASS INVBVFC.
