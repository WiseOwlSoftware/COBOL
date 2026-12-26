*>--- conformance-case
*> id: read_advancing_on_lock_of_its_own_lock
*> rules: [2002-GR-14.8.29.3-19, 2014-GR-14.9.29.3-20, GR-14.9.30.4-22,
*>    GR-14.9.30.4-8, 2014-GR-14.9.29.3-8, 2002-GR-14.8.29.3-7]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-39, A.4.7]
*> source-format: free
*>---
*> §2002:14.8.29.3 GR19 (§2014:14.9.29.3 GR20, §2023:14.9.30.4 GR22): ADVANCING ON LOCK passes over a record when "the record to
*> be made available is locked by another file connector". F is open for file sharing and its own connector holds the lock of
*> record 1, set by READ WITH LOCK and kept, for the locks of the file are manual and on multiple records. No other
*> connector is open. START sets the file position indicator to record 1, so READ NEXT gives record 1, then record 2.
*> Fails if every locked record is passed over, whichever file connector holds the lock.
IDENTIFICATION DIVISION.
PROGRAM-ID. RDADVOWN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rdadvown.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F BLOCK CONTAINS 1 RECORDS.
01 F-R PIC X(3).
WORKING-STORAGE SECTION.
01 RK PIC 9(4).
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 1 TO RK
    WRITE F-R FROM "ONE"
    MOVE 2 TO RK
    WRITE F-R FROM "TWO"
    CLOSE F
    OPEN I-O F
    MOVE 1 TO RK
    READ F WITH LOCK
        INVALID KEY DISPLAY "NOT FOUND"
    END-READ
    DISPLAY "LOCKED " ST " " F-R
    MOVE 1 TO RK
    START F KEY IS EQUAL TO RK
        INVALID KEY DISPLAY "NO START"
    END-START
    MOVE SPACES TO F-R
    READ F NEXT RECORD ADVANCING ON LOCK
        AT END DISPLAY "AT END"
    END-READ
    DISPLAY "NEXT " ST " " F-R
    READ F NEXT RECORD ADVANCING ON LOCK
        AT END DISPLAY "AT END"
    END-READ
    DISPLAY "NEXT " ST " " F-R
    CLOSE F
    STOP RUN.
