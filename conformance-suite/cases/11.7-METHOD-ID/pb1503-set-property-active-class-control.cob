*>--- conformance-case
*> id: pb1503-set-property-active-class-control
*> rules: [SR-11.7.3-7, 2014-SR-11.7.2-7]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1503-set-property-active-class:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1503CK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY PEER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-P USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING LK-P.
       MAIN.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS PB1503CK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1503CMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB1503CMK.
