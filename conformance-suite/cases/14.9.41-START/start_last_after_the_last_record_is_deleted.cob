*>--- conformance-case
*> id: start_last_after_the_last_record_is_deleted
*> rules: [GR-14.9.41.4-12, 2014-GR-14.9.37.3-12, 2002-GR-14.8.37.3-12]
*> accept: {from: 2002}
*> requires: [A.3-31, A.3-32]
*> source-format: free
*>---
*> §2023:14.9.41.4 GR12 (§2014:14.9.37.3 GR12, §2002:14.8.37.3 GR12): "If LAST is specified, the file position
*> indicator is set to the relative record number of the last existing logical record in the file."
*> The file has the records 2, 5 and 9, and record 9 is deleted, so the last existing one is 5. The READ NEXT after
*> the START makes it available, in the same OPEN and again after a CLOSE and an OPEN.
*> Fails if START LAST takes the highest number the file ever held: record 9, or no record at all.
IDENTIFICATION DIVISION.
PROGRAM-ID. STLADEL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "stladel.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC RELATIVE KEY IS K FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 K PIC 99.
01 KE PIC Z9.
01 ST PIC XX.
PROCEDURE DIVISION.
M-P.
    OPEN OUTPUT F
    MOVE 2 TO K
    WRITE R FROM "TWO "
    MOVE 5 TO K
    WRITE R FROM "FIVE"
    MOVE 9 TO K
    WRITE R FROM "NINE"
    CLOSE F
    OPEN I-O F
    MOVE 9 TO K
    DELETE F RECORD INVALID KEY DISPLAY "NOT DELETED" END-DELETE
    DISPLAY "DELETE " ST
    DISPLAY "SAME OPEN"
    PERFORM SHOW-LAST
    CLOSE F
    OPEN INPUT F
    DISPLAY "NEXT OPEN"
    PERFORM SHOW-LAST
    CLOSE F
    STOP RUN.
SHOW-LAST.
    MOVE 0 TO K
    MOVE SPACES TO R
    START F LAST INVALID KEY DISPLAY "  INVALID KEY" END-START
    DISPLAY "  START " ST
    READ F NEXT RECORD AT END DISPLAY "  AT END" END-READ
    MOVE K TO KE
    DISPLAY "  READ " ST " " KE " " R.
