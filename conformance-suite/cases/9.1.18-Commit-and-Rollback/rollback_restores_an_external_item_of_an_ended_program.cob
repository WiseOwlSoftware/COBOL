*>--- conformance-case
*> id: rollback_restores_an_external_item_of_an_ended_program
*> rules: [GR-9.1.18.4-p1, GR-14.9.36.4-4, GR-14.9.36.4-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:9.1.18.4 and §2023:14.9.36.4 GR4, GR5: the items of a canceled program and of an exited initial program are
*> not restored, except an external item that another active APPLY COMMIT clause names. X is external, and the clause
*> of RBEXA is active all the time.
*> RBEXS commits TWO2 and is canceled; X is then set to SEVN, and the ROLLBACK restores TWO2. RBEXI is INITIAL, sets
*> NINE and is exited, and the ROLLBACK restores TWO2 again. A compiler that drops the item with the clause of the
*> ended program prints SEVN and NINE.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBEXA.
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
    CALL "RBEXS".
    CANCEL "RBEXS".
    MOVE "SEVN" TO X.
    ROLLBACK.
    DISPLAY "CANCELED " X.
    CALL "RBEXI".
    DISPLAY "SET " X.
    ROLLBACK.
    DISPLAY "EXITED " X.
    STOP RUN.
END PROGRAM RBEXA.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBEXS.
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
END PROGRAM RBEXS.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBEXI IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE "NINE" TO X.
    GOBACK.
END PROGRAM RBEXI.
