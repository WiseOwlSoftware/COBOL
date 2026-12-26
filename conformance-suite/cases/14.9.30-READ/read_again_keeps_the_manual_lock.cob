*>--- conformance-case
*> id: read_again_keeps_the_manual_lock
*> rules: [2002-GR-14.8.29.3-10, 2014-GR-14.9.29.3-11, GR-14.9.30.4-11]
*> accept: {from: 2002}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*>---
*> §2023:14.9.30.4 GR11b (§2014:14.9.29.3 GR11b, §2002:14.8.29.3 GR10b): with multiple record locking "no record
*> locks are released, except when the NO LOCK phrase is specified and the record accessed was already locked by
*> that file connector". F1 has manual locks on multiple records. It locks the record and reads it again without a
*> LOCK phrase: the lock stays, and the READ statement of the file connector F2 is unsuccessful with 51. Then F1
*> reads it WITH NO LOCK, which releases the lock, and F2 reads it. A compiler that treats a READ statement without
*> a LOCK phrase as one WITH NO LOCK shows 00 for F2 at once.
IDENTIFICATION DIVISION.
PROGRAM-ID. RDAGAIN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "rdagain.dat" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "rdagain.dat" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(4).
FD F2.
01 R2 PIC X(4).
WORKING-STORAGE SECTION.
01 K PIC 9(4) VALUE 1.
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    MOVE "DATA" TO R1
    WRITE R1 END-WRITE
    CLOSE F1
    OPEN I-O F1
    OPEN I-O F2
    READ F1 WITH LOCK END-READ
    DISPLAY "WITH LOCK    " S1
    READ F1 END-READ
    DISPLAY "AGAIN        " S1
    READ F2 END-READ
    DISPLAY "THE OTHER    " S2
    READ F1 WITH NO LOCK END-READ
    DISPLAY "WITH NO LOCK " S1
    READ F2 END-READ
    DISPLAY "THE OTHER    " S2
    CLOSE F1
    CLOSE F2
    STOP RUN.
