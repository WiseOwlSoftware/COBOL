*>--- conformance-case
*> id: pb1051-implements-by-reference-vs-prototype-by-value-control
*> rules: [GR-9.3.8.2.3-1, SR-11.8.3-2, 2014-SR-11.8.2-2,
*>    2014-GR-9.3.8.1.2-1, 2002-SR-11.7.2-2, 2002-GR-9.3.7.1.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1051-implements-by-reference-vs-prototype-by-value:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBVN7K.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE A.
       END METHOD M.
       END INTERFACE IBVN7K.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN7K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IBVN7K.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IBVN7K.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE A.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN7K.
IDENTIFICATION DIVISION.
PROGRAM-ID. CBVN7MK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM CBVN7MK.
