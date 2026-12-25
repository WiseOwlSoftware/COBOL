*>--- conformance-case
*> id: pb1502-interface-inherits-conflicting-prototypes-control
*> rules: [SR-11.6.3-5, DOC-A.4.10-2, GR-9.3.10-p1, 2014-SR-11.6.2-5,
*>    2014-GR-9.3.10-p1, 2002-GR-9.3.10-p1, 2014-DOC-A.4.9-2]
*> accept: {from: 2002}
*> requires: [A.4.10]
*> source-format: free
*>---
*> The control of
*> pb1502-interface-inherits-conflicting-prototypes: the same
*> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N1K.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N1K.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5AK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE N5AK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5BK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE N5BK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5CK INHERITS FROM N5AK N5BK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N5AK
           INTERFACE N5BK.
       END INTERFACE N5CK.
