*>--- conformance-case
*> id: rollback_restores_an_external_item_an_active_initial_program_names
*> rules: [GR-9.1.18.4-p1, GR-14.9.36.4-4]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:9.1.18.4: the items of a canceled runtime element are not restored, "unless they are external items for which
*> another defining entry subject to an active APPLY COMMIT clause still exists in a runtime element for which the initial
*> attribute has not been specified or that runtime element has not yet been exited".
*> RBIACT has the initial attribute and has not been exited, so the second alternative holds and the first does not. RBIACS
*> commits TWO2 and is canceled; X is then set to SEVN, and the ROLLBACK restores TWO2. A compiler that counts only the clause
*> of a program without the initial attribute prints SEVN.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBIACT IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE "ONE1" TO X.
    COMMIT.
    CALL "RBIACS".
    CANCEL "RBIACS".
    MOVE "SEVN" TO X.
    ROLLBACK.
    DISPLAY "CANCELED " X.
    STOP RUN.
END PROGRAM RBIACT.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBIACS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE "TWO2" TO X.
    COMMIT.
    GOBACK.
END PROGRAM RBIACS.
