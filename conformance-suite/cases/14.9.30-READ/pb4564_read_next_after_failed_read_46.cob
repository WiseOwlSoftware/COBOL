*>--- conformance-case
*> id: pb4564_read_next_after_failed_read_46
*> rules: [GR-14.9.30.4-21, GR-14.9.30.4-19, GR-14.9.30.4-29, GR-9.1.13.7-6, 2014-GR-14.9.29.3-17, 2014-GR-9.1.12.6-6,
*>    2014-GR-14.9.29.3-27]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4564, PB4613. Fails on the fault that record is of: READ NEXT after an unsuccessful random READ returns a record
*> (status 00) instead of status 46.
*> §2023:14.9.30.4 rule 21: "For a sequential READ statement, if the previous READ or START statement for the file connector
*> was unsuccessful, then the READ statement is unsuccessful and the I-O status is set to '46'".
*> §2023:14.9.30.4 rule 19: "An implicit or explicit NEXT phrase or a PREVIOUS phrase results in a sequential read", so READ
*> NEXT is a sequential READ.
*> §2023:14.9.30.4 rule 29: the random READ of relative key 1 is unsuccessful: "If the physical file does not contain such a
*> record, the invalid key condition exists and execution of the READ statement is unsuccessful".
*> §2023:14.9.30.4 rule 18: after an unsuccessful READ, "the file position indicator is set to indicate that no valid record
*> position has been established".
*> §2023:9.1.13.7 rule 6 defines status 46 for exactly this case: "The preceding READ statement referencing that file
*> connector was unsuccessful."
*> §2023:9.1.13.1: a status beginning with 4 is a fatal exception condition, after which "The implementor may either continue
*> or terminate the execution of the run unit"; if it continues, control goes to the end of the READ statement and "Any NOT
*> AT END or NOT INVALID KEY phrase specified for that statement is ignored."
*> The READ NEXT is unsuccessful, makes no record available, and runs neither AT END (no at end condition exists) nor NOT AT
*> END. If the implementation continues the run unit after the fatal status (§2023:9.1.13.1), the expected output is:
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4564FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rdnxt46.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 REC PIC X(4).
WORKING-STORAGE SECTION.
01 RK PIC 9(2) VALUE 0.
01 FS PIC XX VALUE SPACES.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    MOVE 2 TO RK
    MOVE "R002" TO REC
    WRITE REC
    CLOSE F
    OPEN INPUT F
    MOVE 1 TO RK
    READ F
        INVALID KEY DISPLAY "RANDOM READ 1: " FS
    END-READ
    READ F NEXT RECORD
        AT END DISPLAY "AT END: " FS
        NOT AT END DISPLAY "NEXT: " REC " " FS
    END-READ
    DISPLAY "AFTER READ NEXT: " FS
    CLOSE F
    STOP RUN.
