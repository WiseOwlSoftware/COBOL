*>--- conformance-case
*> id: l1c20-property-of-universal-reference-control
*> rules: [SR-8.4.3.9.3-2, 2002-SR-8.4.2.9.2-2,
*>    2014-SR-8.4.2.9.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> l1c20-property-of-universal-reference:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20L-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C20LC
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE L1C20LC.
       01 U USAGE OBJECT REFERENCE.
       01 W PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
            INVOKE L1C20LC "NEW" RETURNING A
            SET U TO A.
            MOVE BAL OF A TO W.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM L1C20L-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C20LC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5) VALUE 7.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-BAL TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS L1C20LC.
