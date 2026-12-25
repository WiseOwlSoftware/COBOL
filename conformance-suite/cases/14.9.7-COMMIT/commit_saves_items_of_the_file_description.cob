*>--- conformance-case
*> id: commit_saves_items_of_the_file_description
*> rules: [GR-14.9.7.4-5, GR-14.9.36.4-3]
*> accept: {from: 2023}
*> requires: [A.3-37, A.3-6, A.4.11, A.4.3]
*> source-format: free
*>---
*> §2023:14.9.7.4 GR5: the data items of the active APPLY COMMIT clauses are saved. "This includes the file
*> status data items and data-items specified in the linage or record clauses of the file descriptions."
*> The clause names the two files only. L is the item of the RECORD clause, N the item of the LINAGE clause and
*> ST the file status item. FO, TP and BT are the items of the FOOTING, TOP and BOTTOM phrases of the LINAGE clause.
*> Before the COMMIT statement each has another value than at the start of the run unit, after it each gets a third
*> one, and ROLLBACK restores the values of the COMMIT (§2023:14.9.36.4 GR3): 5, 20, 00, 15, 2 and 3.
*> A compiler that saves only the files displays 9, 30, ZZ, 16, 4 and 5; one that saves only the item of the LINAGE
*> clause itself displays 16, 4 and 5 on the second line.
IDENTIFICATION DIVISION.
PROGRAM-ID. CSIFD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "csifdf.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT P ASSIGN TO "csifdp.dat" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON F P.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS DEPENDING ON L.
01 FR PIC X(10).
FD P LINAGE IS N LINES WITH FOOTING AT FO LINES AT TOP TP LINES AT BOTTOM BT.
01 PR PIC X(10).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 L PIC 99 VALUE 7.
01 N PIC 99 VALUE 25.
01 FO PIC 99 VALUE 12.
01 TP PIC 99 VALUE 1.
01 BT PIC 99 VALUE 1.
01 LE PIC Z9.
01 NE PIC Z9.
01 FE PIC Z9.
01 TE PIC Z9.
01 BE PIC Z9.
PROCEDURE DIVISION.
M-P.
    OPEN OUTPUT F P
    MOVE 5 TO L
    MOVE 20 TO N
    MOVE 15 TO FO
    MOVE 2 TO TP
    MOVE 3 TO BT
    COMMIT
    MOVE 9 TO L
    MOVE 30 TO N
    MOVE 16 TO FO
    MOVE 4 TO TP
    MOVE 5 TO BT
    MOVE "ZZ" TO ST
    ROLLBACK
    MOVE L TO LE
    MOVE N TO NE
    DISPLAY "RECORD " LE " LINAGE " NE " STATUS " ST
    MOVE FO TO FE
    MOVE TP TO TE
    MOVE BT TO BE
    DISPLAY "FOOTING " FE " TOP " TE " BOTTOM " BE
    CLOSE F P
    STOP RUN.
