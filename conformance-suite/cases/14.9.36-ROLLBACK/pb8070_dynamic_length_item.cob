*>--- conformance-case
*> id: pb8070_dynamic_length_item
*> rules: [GR-14.9.36.4-3, GR-12.4.6.3.4-1, GR-9.1.18.1-p1, GR-9.1.18.2-p1, GR-9.1.18.3-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state
*> they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT
*> statements had previously been executed." DY is a level 01 working-storage item (§2023:12.4.6.3.3 SR3) and holds xyz
*> at the start of the run unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC02.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON DY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DY PIC X DYNAMIC LENGTH VALUE "xyz".
PROCEDURE DIVISION.
    MOVE "longer text" TO DY
    ROLLBACK
    DISPLAY DY "|" FUNCTION LENGTH(DY)
    STOP RUN.
