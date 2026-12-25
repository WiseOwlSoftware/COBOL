*>--- conformance-case
*> id: write_random_with_each_retry_phrase
*> rules: [2002-FMT-14.8.47.1]
*> accept: [2002]
*> requires: [A.4.7]
*> source-format: free
*>---
*> §2002:14.8.47.1, format 2 (random): the retry-phrase may follow the record and the FROM phrase, before the
*> INVALID KEY phrases.
*> No record is locked, so each WRITE succeeds, 00, whatever the retry-phrase says, and the three records are
*> read back. A compiler that does not know the phrase in this format refuses the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRERP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "wrerp.dat" ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM RELATIVE KEY IS K FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-R PIC X(5).
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 ST PIC XX.
PROCEDURE DIVISION.
M-P.
    OPEN OUTPUT F
    WRITE F-R FROM "FIRST" RETRY 1 TIMES
        INVALID KEY DISPLAY "INVALID KEY"
    END-WRITE
    DISPLAY "TIMES " ST
    MOVE 2 TO K
    WRITE F-R FROM "SECND" RETRY FOR 1 SECONDS
        INVALID KEY DISPLAY "INVALID KEY"
        NOT INVALID KEY DISPLAY "WRITTEN"
    END-WRITE
    DISPLAY "SECONDS " ST
    MOVE 3 TO K
    WRITE F-R FROM "THIRD" RETRY FOREVER
        INVALID KEY DISPLAY "INVALID KEY"
    END-WRITE
    DISPLAY "FOREVER " ST
    CLOSE F
    OPEN INPUT F
    MOVE 1 TO K
    READ F INVALID KEY DISPLAY "NO RECORD" END-READ
    DISPLAY F-R
    MOVE 2 TO K
    READ F INVALID KEY DISPLAY "NO RECORD" END-READ
    DISPLAY F-R
    MOVE 3 TO K
    READ F INVALID KEY DISPLAY "NO RECORD" END-READ
    DISPLAY F-R
    CLOSE F
    STOP RUN.
