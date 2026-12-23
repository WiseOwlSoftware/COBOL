*>--- conformance-case
*> id: pb8070_elementary_pointer
*> rules: [GR-14.9.36.4-3, GR-12.4.6.3.4-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state
*> they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT
*> statements had previously been executed."
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC03.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON P.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE POINTER.
01 X PIC X.
PROCEDURE DIVISION.
    SET P TO ADDRESS OF X
    COMMIT
    SET P TO NULL
    ROLLBACK
    IF P = ADDRESS OF X DISPLAY "PTR OK" ELSE DISPLAY "PTR LOST" END-IF
    STOP RUN.
