*>--- conformance-case
*> id: suite23_status_34_size_implied
*> rules: [GR-9.1.13.6-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:9.1.13.6 GR4 b): I-O status 34 where "the associated DEPENDING ON item contains a value that makes the
*> number of bytes in the record exceed the value specified or implied by the file description entry."
*> The FD has no RECORD clause, so its record description implies the size: R-REC has at most 1 + 5 bytes. WS-N, the
*> DEPENDING ON item, holds 5 while the two records are written and while the first is read; then it holds 9, which
*> makes a record of 10 bytes. The status is a fatal one, so the USE procedure that shows it ends the run unit.
*> Fails if the size is compared only where a RECORD clause specifies it (READ B), or if another status is set.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST34I.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23ST34I.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R-REC.
    05 R-HEAD PIC X.
    05 R-CHAR PIC X OCCURS 1 TO 5 TIMES DEPENDING ON WS-N.
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 WS-N PIC 9 VALUE 5.
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
USE-P.
    DISPLAY "USE " ST
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "AVWXYZ" TO R-REC
    WRITE R-REC
    MOVE "BVWXYZ" TO R-REC
    WRITE R-REC
    CLOSE F
    OPEN INPUT F
    PERFORM READ-P
    MOVE 9 TO WS-N
    PERFORM READ-P
    CLOSE F
    STOP RUN.
READ-P.
    READ F AT END DISPLAY "END OF FILE" END-READ
    DISPLAY "READ " R-HEAD " " ST.
