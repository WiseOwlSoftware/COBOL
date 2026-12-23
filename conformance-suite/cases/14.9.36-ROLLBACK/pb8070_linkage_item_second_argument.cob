*>--- conformance-case
*> id: pb8070_linkage_item_second_argument
*> rules: [GR-14.9.36.4-3, GR-12.4.6.3.4-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state
*> they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT
*> statements had previously been executed." The second CALL passes B, which has held only B before the MOVE; the
*> content of the first argument is not a state B was ever in.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC06A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X VALUE "A".
01 B PIC X VALUE "B".
PROCEDURE DIVISION.
    CALL "FXC06B" USING A
    DISPLAY A
    CALL "FXC06B" USING B
    DISPLAY B
    STOP RUN.
END PROGRAM FXC06A.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC06B.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON L.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X.
PROCEDURE DIVISION USING L.
    MOVE "Z" TO L
    ROLLBACK
    GOBACK.
END PROGRAM FXC06B.
