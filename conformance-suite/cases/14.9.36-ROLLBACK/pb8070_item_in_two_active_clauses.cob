*>--- conformance-case
*> id: pb8070_item_in_two_active_clauses
*> rules: [GR-14.9.36.4-3, GR-12.4.6.3.4-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state
*> they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT
*> statements had previously been executed." E holds 1 at the COMMIT; the later activation of B3S, whose clause
*> names E too, is no COMMIT.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC05A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9 EXTERNAL.
PROCEDURE DIVISION.
    MOVE 1 TO E
    COMMIT
    MOVE 5 TO E
    CALL "FXC05B"
    ROLLBACK
    DISPLAY E
    STOP RUN.
END PROGRAM FXC05A.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC05B.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9 EXTERNAL.
PROCEDURE DIVISION.
    MOVE 6 TO E
    GOBACK.
END PROGRAM FXC05B.
