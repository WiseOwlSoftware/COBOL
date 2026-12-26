*>--- conformance-case
*> id: write_sequential_releases_the_single_record_lock
*> rules: [2002-GR-14.8.47.3-7, 2014-GR-14.9.47.3-8, GR-14.9.51.4-10]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-34, A.4.7]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR10 (§2014:14.9.47.3 GR8, §2002:14.8.47.3 GR7), under ALL FILES: "If the locking mode of the write
*> file connector is single record locking, any record lock associated with that file connector is released by the
*> execution of the WRITE statement."
*> The file is sequential and holds no record. F1, whose LOCK MODE clause has no MULTIPLE phrase, has it open in the
*> extend mode, F2 in the input mode. F1 writes TWO WITH LOCK, and F2 is refused it, status 51; the file position
*> indicator is then unchanged (§2023:14.9.30.4 GR10). F1 writes THREE without the phrase: the lock on TWO
*> is released, and F2 reads TWO and then THREE. BLOCK CONTAINS 1 RECORDS keeps the records in physical blocks of
*> their own.
*> A compiler whose sequential WRITE keeps the earlier lock displays 51 for the second READ.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKWRSEQR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "lkwrseqr.dat" ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "lkwrseqr.dat" ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD F1 BLOCK CONTAINS 1 RECORDS.
01 R1 PIC X(5).
FD F2 BLOCK CONTAINS 1 RECORDS.
01 R2 PIC X(5).
WORKING-STORAGE SECTION.
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    CLOSE F1
    OPEN EXTEND F1
    OPEN INPUT F2
    DISPLAY "OPEN " S1 " " S2
    MOVE "TWO" TO R1
    WRITE R1 WITH LOCK
    DISPLAY "WRITE WITH LOCK " S1
    READ F2 AT END DISPLAY "END 1" END-READ
    DISPLAY "READ " S2
    MOVE "THREE" TO R1
    WRITE R1
    DISPLAY "WRITE           " S1
    MOVE SPACES TO R2
    READ F2 AT END DISPLAY "END 2" END-READ
    DISPLAY "READ " S2 " " R2
    MOVE SPACES TO R2
    READ F2 AT END DISPLAY "END 3" END-READ
    DISPLAY "READ " S2 " " R2
    CLOSE F1 F2
    STOP RUN.
