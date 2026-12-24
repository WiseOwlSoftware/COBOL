*>--- conformance-case
*> id: pb8070_group_with_dynamic_length
*> rules: [GR-14.9.36.4-3, GR-12.4.6.3.4-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state
*> they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT
*> statements had previously been executed."
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC04.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON GD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GD. 05 GDL PIC X DYNAMIC LENGTH LIMIT 20 VALUE "hello". 05 GDX PIC X VALUE "g".
PROCEDURE DIVISION.
    MOVE "w" TO GDL MOVE "h" TO GDX
    ROLLBACK
    DISPLAY GDL "|" FUNCTION LENGTH(GDL) "|" GDX
    STOP RUN.
