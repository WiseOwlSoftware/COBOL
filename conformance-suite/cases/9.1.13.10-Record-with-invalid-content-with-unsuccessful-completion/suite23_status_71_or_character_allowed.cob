*>--- conformance-case
*> id: suite23_status_71_or_character_allowed
*> rules: [GR-9.1.13.10-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.13.10: "I-O status =71. An attempt was made to rewrite or write a record to a line sequential file
*> and the record area contains one or more characters not in the implementor-defined character set for the
*> file. The write or rewrite operation was unsuccessful and the record area remains unchanged."
*> The character set is the implementor's, so no character is outside every implementation's. The record holds
*> the character X"00" between A and B. Either it is in the set, and the WRITE is successful (00); or it is
*> not, and then the status is 71 and no other, and the record area still holds the three characters. The
*> program accepts these two outcomes. 71 is a fatal status, so the USE procedure ends the run unit.
*> Fails if the WRITE sets another status (OTHER), or if the unsuccessful WRITE changes the record area.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST71.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23ST71.DAT" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 THREE PIC X(3) VALUE SPACES.
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
USE-P.
    IF ST = "71"
        IF F-REC = THREE
            DISPLAY "71 WITH THE RECORD AREA, OR 00"
        ELSE
            DISPLAY "THE RECORD AREA HAS CHANGED"
        END-IF
    ELSE
        DISPLAY "OTHER " ST
    END-IF
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    MOVE "A" TO THREE(1:1)
    MOVE X"00" TO THREE(2:1)
    MOVE "B" TO THREE(3:1)
    OPEN OUTPUT F
    MOVE "ABC" TO F-REC
    WRITE F-REC
    DISPLAY "LETTERS " ST
    MOVE THREE TO F-REC
    WRITE F-REC
    IF ST = "00"
        DISPLAY "71 WITH THE RECORD AREA, OR 00"
    ELSE
        DISPLAY "OTHER " ST
    END-IF
    CLOSE F
    STOP RUN.
