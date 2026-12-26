*>--- conformance-case
*> id: read_previous_advancing_on_lock_gives_the_record_before
*> rules: [2002-GR-14.8.29.3-19, 2014-GR-14.9.29.3-20, GR-14.9.30.4-22]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-39, A.4.7]
*> source-format: free
*>---
*> §2002:14.8.29.3 GR19 (§2014:14.9.29.3 GR20, §2023:14.9.30.4 GR22): when "the record to be made available is locked by
*> another file connector, this action is repeated until either an unlocked record is read or the end of the file is
*> encountered if NEXT is specified or implied, or the beginning of file is encountered if PREVIOUS is specified. A record
*> operation conflict condition does not exist."
*> The file has the records 1 to 4, one in a block. The connector FL holds the lock of record 3. START sets the file
*> position indicator of F to record 4, and the first READ PREVIOUS gives that record. The next one, with ADVANCING ON LOCK,
*> passes over record 3 and gives record 2, successfully; the one after it gives record 1, and only then is there no
*> previous record.
*> Fails if a locked record ends the search backward (at end, 10), is a conflict (51), or if the search goes one record too
*> far (record 1 comes first).
IDENTIFICATION DIVISION.
PROGRAM-ID. RDPRVADV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FL ASSIGN TO "rdprvadv.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS LK
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL
        FILE STATUS IS LS.
    SELECT F ASSIGN TO "rdprvadv.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FL BLOCK CONTAINS 1 RECORDS.
01 L-R PIC X(5).
FD F BLOCK CONTAINS 1 RECORDS.
01 F-R PIC X(5).
WORKING-STORAGE SECTION.
01 LK PIC 9(4).
01 LS PIC XX.
01 RK PIC 9(4).
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FL
    MOVE 1 TO LK
    WRITE L-R FROM "ONE"
    MOVE 2 TO LK
    WRITE L-R FROM "TWO"
    MOVE 3 TO LK
    WRITE L-R FROM "THREE"
    MOVE 4 TO LK
    WRITE L-R FROM "FOUR"
    CLOSE FL
    OPEN I-O FL F
    MOVE 3 TO LK
    READ FL WITH LOCK
        INVALID KEY DISPLAY "NOT FOUND"
    END-READ
    DISPLAY "LOCKED " LS " " L-R
    MOVE 4 TO RK
    START F KEY IS EQUAL TO RK
        INVALID KEY DISPLAY "NO START"
    END-START
    READ F PREVIOUS RECORD
        AT END DISPLAY "AT END"
    END-READ
    DISPLAY "PREVIOUS " ST " " F-R
    PERFORM 2 TIMES
        MOVE SPACES TO F-R
        READ F PREVIOUS RECORD ADVANCING ON LOCK
            AT END DISPLAY "AT END"
        END-READ
        DISPLAY "ADVANCING " ST " " F-R
    END-PERFORM
    READ F PREVIOUS RECORD ADVANCING ON LOCK
        AT END DISPLAY "AT END " ST
        NOT AT END DISPLAY "WRONG " F-R
    END-READ
    CLOSE FL F
    STOP RUN.
