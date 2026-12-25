*>--- conformance-case
*> id: read_start_open_mode_47
*> rules: [GR-9.1.13.7-7, GR-14.9.30.4-2, GR-14.9.41.4-1, 2014-GR-9.1.12.6-7, 2014-GR-14.9.29.3-1, 2014-GR-14.9.37.3-1,
*>    2002-GR-9.1.12.6-7, 2002-GR-14.8.29.3-1, 2002-GR-14.8.37.3-1,
*>    GR-14.7.3-p1, GR-14.9.27.4-6]
*> accept: {from: 2002}
*> requires: [A.3-34, A.4.12]
*> source-format: free
*>---
*> §2014:9.1.12.6 GR7: "I-O status = 47. The execution of a READ or START statement is attempted referencing a file connector
*> that is not open in the input or I-O mode." §2014:14.9.29.3 GR1 says it of the READ and §2014:14.9.37.3 GR1 of the START.
*> A sequential READ, a random READ and a START, each while the file is not open and while it is open in the output mode; and
*> a READ of a sequential file open in the extend mode. Each is 47. In the input mode the START and the READs are 00.
*> 47 is no at end or invalid key condition and no success, so no phrase of the statement is executed. The action after a
*> fatal status is the implementor's (§2014:9.1.12), so the USE procedures leave by RESUME.
IDENTIFICATION DIVISION.
PROGRAM-ID. MODE47.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "mode47r.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
    SELECT S ASSIGN TO "mode47s.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
FD S.
01 T PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9(2) VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F S.
D1-P.
    DISPLAY "USE " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    DISPLAY "NOT OPEN"
    PERFORM THREE-STATEMENTS
    OPEN OUTPUT F
    MOVE "R001" TO R
    WRITE R
    DISPLAY "OUTPUT " FS
    PERFORM THREE-STATEMENTS
    CLOSE F
    OPEN INPUT F
    DISPLAY "INPUT " FS
    PERFORM THREE-STATEMENTS
    CLOSE F
    OPEN OUTPUT S
    MOVE "S001" TO T
    WRITE T
    CLOSE S
    OPEN EXTEND S
    DISPLAY "EXTEND " FS
    READ S
        AT END DISPLAY "AT END " FS
        NOT AT END DISPLAY "READ " FS " " T
    END-READ
    CLOSE S
    STOP RUN.
THREE-STATEMENTS.
    MOVE 1 TO RK
    READ F
        INVALID KEY DISPLAY "INVALID KEY " FS
        NOT INVALID KEY DISPLAY "READ " FS " " R
    END-READ
    MOVE 1 TO RK
    START F KEY IS EQUAL TO RK
        INVALID KEY DISPLAY "INVALID KEY " FS
        NOT INVALID KEY DISPLAY "START " FS
    END-START
    READ F NEXT RECORD
        AT END DISPLAY "AT END " FS
        NOT AT END DISPLAY "READ NEXT " FS " " R
    END-READ.
