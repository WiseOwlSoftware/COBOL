*>--- conformance-case
*> id: suite23_permanent_error_stays_in_effect
*> rules: [GR-9.1.13.1-p6, GR-9.1.13.6-4]
*> accept: {from: 2023}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2023:9.1.13.1: "Permanent error. ... The permanent error condition remains in effect for all subsequent
*> input-output operations on the file unless an implementor-defined technique is invoked to correct the
*> permanent error condition."
*> The first record of the file has a count of 9, and with nine characters it would have more bytes than the
*> file description entry allows, so its READ is unsuccessful with the status 34 (§2023:9.1.13.6 item 4 b). The
*> second record has a count of 5 and is a good one, and the READ asks for it by its number. It is
*> unsuccessful too, with a status of the class 3, for the error is still in effect and the program does nothing
*> to correct it. The USE procedure of the file goes on with the next statement after each READ. That the second
*> record is a good one is shown first, by the connector FG, which is closed before FR is opened. The CLOSE of FR
*> is an input-output operation on the file too, so the text lets it be unsuccessful as well: nothing after it is
*> displayed, by the USE procedure neither.
*> Fails if the second READ of FR is successful.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23PERM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "S23PERM.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL FILE STATUS IS ST.
    SELECT FR ASSIGN TO "S23PERM.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS NUM
        FILE STATUS IS ST.
    SELECT FG ASSIGN TO "S23PERM.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS NUM
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FW RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
01 W-REC PIC X(6).
FD FR RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
01 R-REC.
    05 R-COUNT PIC 9.
    05 R-CHAR PIC X OCCURS 0 TO 5 TIMES DEPENDING ON R-COUNT.
FD FG RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
01 G-REC.
    05 G-COUNT PIC 9.
    05 G-CHAR PIC X OCCURS 0 TO 5 TIMES DEPENDING ON G-COUNT.
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 NUM PIC 9 VALUE 2.
01 SHOWN PIC X VALUE "Y".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FR.
USE-P.
    IF SHOWN = "Y" DISPLAY "USE " ST(1:1) END-IF
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT FW
    MOVE "9ABCDE" TO W-REC
    WRITE W-REC
    MOVE "5VWXYZ" TO W-REC
    WRITE W-REC
    CLOSE FW
    OPEN INPUT FG
    READ FG INVALID KEY DISPLAY "NO RECORD 2" END-READ
    DISPLAY "A GOOD RECORD " ST " " G-CHAR(1) G-CHAR(5)
    CLOSE FG
    MOVE 1 TO NUM
    OPEN INPUT FR
    READ FR
    DISPLAY "RECORD 1 " ST
    MOVE 2 TO NUM
    READ FR
    DISPLAY "RECORD 2 CLASS " ST(1:1)
    MOVE "N" TO SHOWN
    CLOSE FR
    STOP RUN.
