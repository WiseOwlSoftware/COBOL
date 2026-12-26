*>--- conformance-case
*> id: write_suppressed_key_is_no_duplicate
*> rules: [GR-14.9.51.4-41]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.51.4 GR41: "Key entries that are suppressed shall not cause a duplicate key condition to exist."
*> The alternate key has the DUPLICATES phrase, so a duplicate shows as the status 02 of a successful WRITE statement
*> (§2023:9.1.13.2 item 2 c). The second record with XX, the suppression value, gives 00, and the second with AA 02.
*> Fails if the status 02 comes from a comparison with the keys of all records, the suppressed ones included.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRSUP02.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "wrsup02.dat" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM RECORD KEY IS F-KEY
        ALTERNATE RECORD KEY IS F-ALT WITH DUPLICATES SUPPRESS WHEN "XX"
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC.
   05 F-KEY PIC X.
   05 F-ALT PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "1XX" TO F-REC
    PERFORM WRITE-F
    DISPLAY "FIRST XX " ST
    MOVE "2AA" TO F-REC
    PERFORM WRITE-F
    DISPLAY "FIRST AA " ST
    MOVE "3XX" TO F-REC
    PERFORM WRITE-F
    DISPLAY "SECOND XX " ST
    MOVE "4AA" TO F-REC
    PERFORM WRITE-F
    DISPLAY "SECOND AA " ST
    CLOSE F
    STOP RUN.
WRITE-F.
    WRITE F-REC INVALID KEY DISPLAY "INVALID KEY" END-WRITE.
