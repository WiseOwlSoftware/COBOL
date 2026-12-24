*>--- conformance-case
*> id: pb4530_relative_read_previous_every_record
*> rules: [GR-14.9.30.4-21, 2014-GR-14.9.29.3-19]
*> accept: {from: 2014}
*> requires: [A.3-39]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4530, PB4613. Fails on the fault that record is of: RELATIVE file: consecutive READ PREVIOUS skip records (5, 4,
*> 1 instead of 5, 4, 3, 2, 1).
*> §2023:14.9.30.4 21) c), for a relative file: "If the file position indicator was established by a prior successful READ
*> statement, the first existing record in the physical file whose relative key number is greater than the file position
*> indicator if NEXT is specified or implied or is less than the file position indicator if PREVIOUS is specified is
*> selected." §2023:14.9.30.4 21) f): "If a record is made available, the file position indicator is set to the relative
*> record number of the record made available." So each READ PREVIOUS makes available the nearest existing record below the
*> last one read (the same "first ... in the reading direction" wording that makes READ NEXT return the nearest record
*> above), and the at end condition exists once no record precedes it (§2023:14.9.30.4 21), status '10'). The PREVIOUS phrase
*> is in the 2014 edition (since 2002).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4530FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "relprev.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC 9.
WORKING-STORAGE SECTION.
01 RK PIC 9.
01 ST PIC XX.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    PERFORM VARYING RK FROM 1 BY 1 UNTIL RK > 5
        MOVE RK TO R
        WRITE R
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    MOVE 5 TO RK
    READ F RECORD
    DISPLAY "KEY 5 " R " " ST
    PERFORM 5 TIMES
        READ F PREVIOUS RECORD
            AT END DISPLAY "PREV AT END " ST
            NOT AT END DISPLAY "PREV " R " KEY " RK " " ST
        END-READ
    END-PERFORM
    CLOSE F
    STOP RUN.
