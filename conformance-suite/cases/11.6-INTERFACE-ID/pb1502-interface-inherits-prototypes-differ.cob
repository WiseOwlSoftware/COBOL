*>--- conformance-case
*> id: pb1502-interface-inherits-prototypes-differ
*> rules: [2002-SR-11.5.2-5, 2014-SR-11.6.2-5, SR-11.6.3-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1502-interface-inherits-prototypes-differ-control
*> requires: [A.4.10]
*> source-format: free
*>---
*> The inherited prototypes of SPEAK differ, so N5C conforms to
*> neither inherited interface.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5A.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION USING X.
       END METHOD SPEAK.
       END INTERFACE N5A.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5B.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE N5B.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5C INHERITS FROM N5A N5B. *> <<
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N5A
           INTERFACE N5B.
       END INTERFACE N5C.
