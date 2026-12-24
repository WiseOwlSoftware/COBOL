*>--- conformance-case
*> id: pb4529_indexed_duplicate_alternate_key_02
*> rules: [GR-9.1.13.2-2, 2014-GR-9.1.12.1-2]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4529, PB4613. Fails on the fault that record is of: BDB indexed files: WRITE and READ NEXT through a duplicate
*> alternate key return status 00, not 02.
*> §2023:9.1.13.2 2): "I-O status = 02. The input-output statement is successfully executed but a duplicate key is detected."
*> Its item a): "For a READ statement with the NEXT phrase specified or implied, the key value for the current key of
*> reference is equal to the value of the same key in the next record in the physical file." Its item c): "For a REWRITE or
*> WRITE statement, the record just written created a duplicate key value for at least one alternate record key for which
*> duplicates are allowed." The second WRITE creates a second 'XX'; after the START on A, the first READ NEXT returns 01XX
*> and the next record in A order (02XX) has the same A, so 02; the second READ NEXT returns the last 'XX', so 00. Status 02
*> and these cases are in the 2014 edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4529FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "dupnext.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS K
        ALTERNATE RECORD KEY IS A WITH DUPLICATES
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R.
   05 K PIC X(2).
   05 A PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    MOVE "01XX" TO R
    WRITE R
    MOVE "02XX" TO R
    WRITE R
    DISPLAY "WRITE DUP " ST
    CLOSE F
    OPEN INPUT F
    MOVE "XX" TO A
    START F KEY IS EQUAL TO A
    READ F NEXT RECORD
    DISPLAY "READ 1 " R " " ST
    READ F NEXT RECORD
    DISPLAY "READ 2 " R " " ST
    CLOSE F
    STOP RUN.
