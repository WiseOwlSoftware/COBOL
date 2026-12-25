*>--- conformance-case
*> id: rollback_restores_items_of_the_file_description
*> rules: [GR-9.1.18.3-p1, GR-9.1.18.4-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-37, A.4.3, A.4.11]
*> source-format: free
*>---
*> §2023:9.1.18.3: "The related file status settings are also saved, as are any data-items referenced by the linage
*> and record clauses of the file descriptions." §2023:9.1.18.4: "Any related file status settings are also restored,
*> as are any data-items referenced by the linage and record clauses of the file descriptions."
*> RECLEN is the item of the RECORD clause of V, and BODY, TOPM the items of the LINAGE clause of P. The APPLY COMMIT
*> clause names the two files alone. STAYS is named nowhere, so a ROLLBACK leaves it as it is. The COMMIT saves 3, 20
*> and 2; the first ROLLBACK brings them back, and so does the second. A compiler that restores the items of the APPLY
*> COMMIT clause alone prints 5, 30 and 4; one that restores the values at the start of the run unit prints 7, 9 and
*> 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBFDITEM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT V ASSIGN TO "RBFDV.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT P ASSIGN TO "RBFDP.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON V P.
DATA DIVISION.
FILE SECTION.
FD V RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS DEPENDING ON RECLEN.
01 VR PIC X(9).
FD P LINAGE IS BODY LINES LINES AT TOP TOPM.
01 PR PIC X(4).
WORKING-STORAGE SECTION.
01 RECLEN PIC 9 VALUE 7.
01 BODY PIC 99 VALUE 9.
01 TOPM PIC 9 VALUE 1.
01 STAYS PIC 9 VALUE 6.
01 E1 PIC Z9.
01 E2 PIC Z9.
01 E3 PIC Z9.
01 E4 PIC Z9.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT V P
    MOVE 3 TO RECLEN
    MOVE 20 TO BODY
    MOVE 2 TO TOPM
    COMMIT
    PERFORM CHANGE-THEM
    ROLLBACK
    PERFORM SHOW-THEM
    PERFORM CHANGE-THEM
    ROLLBACK
    PERFORM SHOW-THEM
    CLOSE V P
    COMMIT
    STOP RUN.
CHANGE-THEM.
    MOVE 5 TO RECLEN
    MOVE 30 TO BODY
    MOVE 4 TO TOPM
    MOVE 8 TO STAYS.
SHOW-THEM.
    MOVE RECLEN TO E1
    MOVE BODY TO E2
    MOVE TOPM TO E3
    MOVE STAYS TO E4
    DISPLAY E1 E2 E3 E4.
END PROGRAM RBFDITEM.
