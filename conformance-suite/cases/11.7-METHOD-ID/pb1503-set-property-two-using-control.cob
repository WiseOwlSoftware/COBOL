*>--- conformance-case
*> id: pb1503-set-property-two-using-control
*> rules: [SR-11.7.3-7, 2014-SR-11.7.2-7]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1503-set-property-two-using:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1503AK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(4).
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9(4).
       01 LK-B PIC 9(4).
       PROCEDURE DIVISION USING LK-A.
       MAIN.
           MOVE LK-A TO W-BAL.
       END METHOD.
       END OBJECT.
       END CLASS PB1503AK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1503AMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB1503AMK.
