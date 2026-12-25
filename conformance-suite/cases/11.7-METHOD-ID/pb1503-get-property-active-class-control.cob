*>--- conformance-case
*> id: pb1503-get-property-active-class-control
*> rules: [SR-11.7.3-6, 2014-SR-11.7.2-6]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1503-get-property-active-class:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1503BK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           SET LK-R TO NULL.
       END METHOD.
       END FACTORY.
       END CLASS PB1503BK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1503BMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB1503BMK.
