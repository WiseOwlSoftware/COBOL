*>--- conformance-case
*> id: commit_does_not_save_the_item_of_a_deactivated_clause
*> rules: [GR-14.9.7.4-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:14.9.7.4 GR5: "The contents of all data-items referenced in the remaining active APPLY COMMIT clauses are saved for
*> potential use in a subsequent rollback." GR3 says which remain: "The COMMIT statement also deactivates any APPLY COMMIT clauses
*> in exited initial programs and canceled runtime elements."
*> X, Y and Z are external. The clause of CMDEAI, an INITIAL program, names X, and the clause of CMDEAC names Y; the first has been
*> exited and the second canceled when COMMIT is executed. The clause of CMDEAM names Z and remains. After the COMMIT each item gets C,
*> and ROLLBACK restores Z alone to B, the value at the COMMIT.
*> A compiler that also saves the items of the clauses this COMMIT deactivates displays B for X or for Y.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMDEAM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON Z.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X EXTERNAL.
01 Y PIC X EXTERNAL.
01 Z PIC X EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "A" TO X
    MOVE "A" TO Y
    MOVE "B" TO Z
    CALL "CMDEAI"
    CALL "CMDEAC"
    CANCEL "CMDEAC"
    DISPLAY "AT COMMIT " X Y Z
    COMMIT
    MOVE "C" TO X
    MOVE "C" TO Y
    MOVE "C" TO Z
    ROLLBACK
    DISPLAY "AFTER ROLLBACK " X Y Z
    STOP RUN.
END PROGRAM CMDEAM.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMDEAI IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "B" TO X
    GOBACK.
END PROGRAM CMDEAI.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMDEAC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON Y.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Y PIC X EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "B" TO Y
    GOBACK.
END PROGRAM CMDEAC.
