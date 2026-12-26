*>--- conformance-case
*> id: read_previous_after_open_without_record_1
*> rules: [2002-GR-14.8.29.3-18, 2014-GR-14.9.29.3-19]
*> accept: [2002, 2014]
*> requires: [A.3-39]
*> source-format: free
*>---
*> §2002:14.8.29.3 GR18c2 (§2014:14.9.29.3 GR19c2): when the file position indicator was established by a prior
*> OPEN statement and "PREVIOUS is specified", the record is the first existing one "whose record number or key
*> value is less than or equal to the file position indicator". OPEN sets the indicator of a relative file to 1
*> (§2002:14.8.26.3 GR12), and the lowest record of this file is number 5: no record satisfies the rule, so the at
*> end condition exists, with the I-O status 10. With NEXT the comparison is "greater than or equal to", which
*> gives record 5. A compiler that has the rule of a later edition, the first existing record for either direction,
*> shows PREVIOUS FIVE.
IDENTIFICATION DIVISION.
PROGRAM-ID. RDPREVSP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rdprevsp.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS K
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 K PIC 9(4).
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 5 TO K
    MOVE "FIVE" TO R
    WRITE R END-WRITE
    MOVE 6 TO K
    MOVE "SIX" TO R
    WRITE R END-WRITE
    CLOSE F
    OPEN INPUT F
    READ F PREVIOUS RECORD
        AT END DISPLAY "PREVIOUS AT END " ST
        NOT AT END DISPLAY "PREVIOUS " R
    END-READ
    CLOSE F
    OPEN INPUT F
    READ F NEXT RECORD
        AT END DISPLAY "NEXT AT END " ST
        NOT AT END DISPLAY "NEXT " R " " ST
    END-READ
    CLOSE F
    STOP RUN.
