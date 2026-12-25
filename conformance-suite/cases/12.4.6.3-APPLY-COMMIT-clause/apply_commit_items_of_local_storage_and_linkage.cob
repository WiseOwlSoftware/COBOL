*>--- conformance-case
*> id: apply_commit_items_of_local_storage_and_linkage
*> rules: [SR-12.4.6.3.3-9]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR9: the file status items and the items of the linage and record clauses "are automatically
*> subject to the APPLY COMMIT clause", and "shall only be specified in the linkage, working-storage or local-storage
*> sections". In ACLLS the file status item and the item of the record clause are in the local-storage section and the
*> item of the linage clause is in the linkage section. Each is changed after the COMMIT and has its value of the
*> COMMIT after the ROLLBACK, the argument in the calling program too.
*> Fails if an item of one of the two sections is refused or keeps its new value.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACLLM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 LN PIC 99 VALUE 10.
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "ACLLS" USING LN
    DISPLAY "ARGUMENT " LN(1:2)
    STOP RUN.
END PROGRAM ACLLM.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACLLS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "acll1.dat" FILE STATUS IS FS.
    SELECT G ASSIGN TO "acll2.dat".
I-O-CONTROL.
    APPLY COMMIT ON F G.
DATA DIVISION.
FILE SECTION.
FD F LINAGE IS L-LN LINES.
01 FR PIC X(4).
FD G RECORD VARYING FROM 1 TO 9 DEPENDING ON RL.
01 GR PIC X(9).
LOCAL-STORAGE SECTION.
01 FS PIC XX VALUE "zz".
01 RL PIC 99 VALUE 4.
LINKAGE SECTION.
01 L-LN PIC 99.
PROCEDURE DIVISION USING L-LN.
MAIN-PARA.
    COMMIT
    MOVE "99" TO FS
    MOVE 9 TO RL
    MOVE 55 TO L-LN
    ROLLBACK
    DISPLAY "STATUS " FS
    DISPLAY "RECORD " RL(1:2)
    DISPLAY "LINAGE " L-LN(1:2)
    GOBACK.
END PROGRAM ACLLS.
