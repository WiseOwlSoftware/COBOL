*>--- conformance-case
*> id: rewrite_open_mode_49
*> rules: [GR-9.1.13.7-9, GR-14.9.35.4-3, GR-9.1.14-L2.1, 2014-GR-9.1.12.6-9, 2014-GR-14.9.33.3-2, 2014-GR-9.1.13-L2.1,
*>    2002-GR-9.1.12.6-9, 2002-GR-14.8.33.3-2, 2002-GR-9.1.13-L2.1, GR-9.1.13.7-3, GR-14.9.35.4-5, 2002-GR-14.8.26.3-4]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35, A.4.12]
*> source-format: free
*>---
*> §2014:14.9.33.3 GR2: "The rewrite file connector shall have an open mode of I-O. If the open mode is some other value or
*> the file is not open, the I-O status in the rewrite file connector is set to '49' and the execution of the REWRITE
*> statement is unsuccessful."
*> The access mode is random, so no preceding READ is asked for and 43 never applies; record 1 exists in every leg. Not
*> open, output and input are 49, I-O is 00, and the READ after each shows the record.
*> §2014:9.1.13: "If the I-O status indicates an unsuccessful completion that is not an invalid key condition, control is
*> transferred according to the rules of any USE EXCEPTION file procedure associated with the file connector": every REWRITE
*> has both INVALID KEY phrases, and 49 executes the USE procedure and neither phrase. The action after a fatal status is the
*> implementor's (§2014:9.1.12), so the USE procedure leaves by RESUME.
IDENTIFICATION DIVISION.
PROGRAM-ID. MODE49.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "mode49.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9(2) VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
D1-P.
    DISPLAY "USE " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    OPEN OUTPUT F
    MOVE "AAAA" TO R
    WRITE R
    DISPLAY "OUTPUT " FS
    MOVE "BBBB" TO R
    PERFORM REWRITE-ONE
    CLOSE F
    DISPLAY "NOT OPEN"
    PERFORM REWRITE-ONE
    OPEN INPUT F
    DISPLAY "INPUT"
    MOVE "BBBB" TO R
    PERFORM REWRITE-ONE
    PERFORM READ-ONE
    CLOSE F
    OPEN I-O F
    DISPLAY "I-O"
    MOVE "BBBB" TO R
    PERFORM REWRITE-ONE
    PERFORM READ-ONE
    CLOSE F
    STOP RUN.
REWRITE-ONE.
    REWRITE R
        INVALID KEY DISPLAY "INVALID KEY " FS
        NOT INVALID KEY DISPLAY "REWRITE " FS
    END-REWRITE.
READ-ONE.
    READ F
    DISPLAY "READ " FS " " R.
