*>--- conformance-case
*> id: commit_and_rollback_release_the_locks_of_every_file
*> rules: [GR-9.1.16-p7, GR-9.1.16-p8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-35, A.4.3, A.4.7]
*> source-format: free
*>---
*> §2023:9.1.16: "A COMMIT statement releases all record locks for files subject to commit and rollback." The next
*> paragraph: "A ROLLBACK statement releases all record locks for files subject to commit and rollback issued since the last
*> successful COMMIT statement".
*> The APPLY COMMIT clause names the two files F1 and F2; G1 and G2 are second file connectors of the same physical files.
*> F1 and F2 each read their record 1 and hold a lock on it, so G1 and G2 get the I-O status 51. After the COMMIT both
*> read the record, 00. F1 and F2 read it again: 51 and 51; after the ROLLBACK 00 and 00.
*> Fails if COMMIT or ROLLBACK releases the record locks of one of the two files only.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRLOCKS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "crlocks1.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K
        SHARING WITH ALL OTHER.
    SELECT F2 ASSIGN TO "crlocks2.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K
        SHARING WITH ALL OTHER.
    SELECT G1 ASSIGN TO "crlocks1.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS S1.
    SELECT G2 ASSIGN TO "crlocks2.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS S2.
I-O-CONTROL.
    APPLY COMMIT ON F1 F2.
DATA DIVISION.
FILE SECTION.
FD F1 BLOCK CONTAINS 1 RECORDS.
01 F1-REC PIC X(3).
FD F2 BLOCK CONTAINS 1 RECORDS.
01 F2-REC PIC X(3).
FD G1 BLOCK CONTAINS 1 RECORDS.
01 G1-REC PIC X(3).
FD G2 BLOCK CONTAINS 1 RECORDS.
01 G2-REC PIC X(3).
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT G1 G2
    MOVE "ONE" TO G1-REC
    WRITE G1-REC
    MOVE "TWO" TO G2-REC
    WRITE G2-REC
    CLOSE G1 G2
    OPEN I-O F1 F2
    OPEN INPUT G1 G2
    READ F1
    READ F2
    PERFORM READ-P
    DISPLAY "LOCKED " S1 " " S2
    COMMIT
    PERFORM READ-P
    DISPLAY "AFTER COMMIT " S1 " " S2
    READ F1
    READ F2
    PERFORM READ-P
    DISPLAY "LOCKED " S1 " " S2
    ROLLBACK
    PERFORM READ-P
    DISPLAY "AFTER ROLLBACK " S1 " " S2
    CLOSE F1 F2 G1 G2
    STOP RUN.
READ-P.
    READ G1
    READ G2.
