*>--- conformance-case
*> id: read_next_passes_over_suppressed_records
*> rules: [GR-14.9.30.4-21]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-39]
*> source-format: free
*>---
*> §2023:14.9.30.4 GR21, for an indexed file, c): "If the key of reference is an alternate key, any record identified
*> as being suppressed by the SUPPRESS WHEN phrase of the ALTERNATE RECORD KEY clause is not considered to exist."
*> The records have the alternate keys 4, 5 and 6, and 5 is the suppression value. START makes the alternate key the
*> key of reference. READ NEXT gives the records 1 and 3 and then finds the end, READ PREVIOUS from the last key
*> gives 3 and 1. By the prime key the record 2 is there. A compiler that takes no notice of the phrase in a
*> sequential READ gives the record 2 in all three passes.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUPWALK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
SPECIAL-NAMES.
    ALPHABET ISO-SEQ IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "supwalk.dat" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        COLLATING SEQUENCE IS ISO-SEQ
        RECORD KEY IS F-KEY
        ALTERNATE RECORD KEY IS A-K WITH DUPLICATES SUPPRESS WHEN "5".
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC.
    05 F-KEY PIC X.
    05 A-K PIC X.
WORKING-STORAGE SECTION.
01 AT-THE-END PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "14" TO F-REC
    WRITE F-REC INVALID KEY DISPLAY "REFUSED 1" END-WRITE
    MOVE "25" TO F-REC
    WRITE F-REC INVALID KEY DISPLAY "REFUSED 2" END-WRITE
    MOVE "36" TO F-REC
    WRITE F-REC INVALID KEY DISPLAY "REFUSED 3" END-WRITE
    CLOSE F
    OPEN INPUT F
    DISPLAY "ALTERNATE KEY, NEXT"
    MOVE "4" TO A-K
    START F KEY IS EQUAL TO A-K INVALID KEY DISPLAY "NOT FOUND" END-START
    PERFORM UNTIL AT-THE-END = "Y"
        READ F NEXT RECORD
            AT END MOVE "Y" TO AT-THE-END
            NOT AT END DISPLAY "RECORD " F-KEY
        END-READ
    END-PERFORM
    DISPLAY "ALTERNATE KEY, PREVIOUS"
    MOVE "N" TO AT-THE-END
    MOVE "6" TO A-K
    START F KEY IS EQUAL TO A-K INVALID KEY DISPLAY "NOT FOUND" END-START
    PERFORM UNTIL AT-THE-END = "Y"
        READ F PREVIOUS RECORD
            AT END MOVE "Y" TO AT-THE-END
            NOT AT END DISPLAY "RECORD " F-KEY
        END-READ
    END-PERFORM
    DISPLAY "PRIME KEY, NEXT"
    MOVE "N" TO AT-THE-END
    MOVE "1" TO F-KEY
    START F KEY IS EQUAL TO F-KEY INVALID KEY DISPLAY "NOT FOUND" END-START
    PERFORM UNTIL AT-THE-END = "Y"
        READ F NEXT RECORD
            AT END MOVE "Y" TO AT-THE-END
            NOT AT END DISPLAY "RECORD " F-KEY
        END-READ
    END-PERFORM
    CLOSE F
    STOP RUN.
