*>--- conformance-case
*> id: suite23_no_next_or_previous_record
*> rules: [GR-9.1.11-3]
*> accept: {from: 2023}
*> requires: [A.3-39]
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.11: the file position indicator "indicates one of the following conditions for the file connector:
*> ... No next or previous logical record exists."
*> A relative file holds the records 2 and 4, a dynamic access connector reads it. After the two records READ
*> NEXT finds no next one: at end, status 10. START at the record 2 establishes a position again; READ PREVIOUS
*> then makes the record 2 available, and the next READ PREVIOUS finds no previous one: at end, status 10.
*> An indexed file with one record shows the same in both directions.
*> Fails if the end is not indicated in one of the directions (the last record comes again, RECORD), or if
*> another status than 10 is set.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23NEXT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RL ASSIGN TO "S23NEXTR.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS NUM FILE STATUS IS ST.
    SELECT IX ASSIGN TO "S23NEXTI.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD RL.
01 RL-REC PIC X(3).
FD IX.
01 IX-REC.
    05 IX-KEY PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 NUM PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RL
    MOVE 2 TO NUM
    MOVE "TWO" TO RL-REC
    WRITE RL-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    MOVE 4 TO NUM
    MOVE "FOR" TO RL-REC
    WRITE RL-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE RL
    OPEN INPUT RL
    PERFORM RL-NEXT 3 TIMES
    MOVE 2 TO NUM
    START RL KEY IS EQUAL TO NUM INVALID KEY DISPLAY "NO RECORD 2" END-START
    PERFORM RL-PREVIOUS 2 TIMES
    CLOSE RL
    OPEN OUTPUT IX
    MOVE "ONE" TO IX-KEY
    WRITE IX-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE IX
    OPEN INPUT IX
    PERFORM IX-NEXT 2 TIMES
    MOVE "ONE" TO IX-KEY
    START IX KEY IS EQUAL TO IX-KEY INVALID KEY DISPLAY "NO KEY ONE" END-START
    PERFORM IX-PREVIOUS 2 TIMES
    CLOSE IX
    STOP RUN.
RL-NEXT.
    READ RL NEXT RECORD
        AT END DISPLAY "RELATIVE NEXT END " ST
        NOT AT END DISPLAY "RELATIVE NEXT RECORD " RL-REC
    END-READ.
RL-PREVIOUS.
    READ RL PREVIOUS RECORD
        AT END DISPLAY "RELATIVE PREVIOUS END " ST
        NOT AT END DISPLAY "RELATIVE PREVIOUS RECORD " RL-REC
    END-READ.
IX-NEXT.
    READ IX NEXT RECORD
        AT END DISPLAY "INDEXED NEXT END " ST
        NOT AT END DISPLAY "INDEXED NEXT RECORD " IX-REC
    END-READ.
IX-PREVIOUS.
    READ IX PREVIOUS RECORD
        AT END DISPLAY "INDEXED PREVIOUS END " ST
        NOT AT END DISPLAY "INDEXED PREVIOUS RECORD " IX-REC
    END-READ.
