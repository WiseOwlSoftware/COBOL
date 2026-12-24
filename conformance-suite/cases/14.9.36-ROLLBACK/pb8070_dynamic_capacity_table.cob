*>--- conformance-case
*> id: pb8070_dynamic_capacity_table
*> rules: [GR-14.9.36.4-3, GR-12.4.6.3.4-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.4]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state
*> they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT
*> statements had previously been executed." At the COMMIT the capacity is 2 and the elements are dd and zz.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC01.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON D-T.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D-T. 05 DTE PIC X(2) OCCURS DYNAMIC CAPACITY IN CP FROM 1 TO 9 INITIALIZED VALUE "dd".
01 C PIC 9.
PROCEDURE DIVISION.
    MOVE "zz" TO DTE(2)
    COMMIT
    MOVE "kk" TO DTE(5) DTE(1)
    ROLLBACK
    MOVE CP TO C
    DISPLAY C " " DTE(1) DTE(2)
    STOP RUN.
