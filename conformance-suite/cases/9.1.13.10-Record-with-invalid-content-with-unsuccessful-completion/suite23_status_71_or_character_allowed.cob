*>--- conformance-case
*> id: suite23_status_71_or_character_allowed
*> rules: [GR-9.1.13.10-1, GR-14.9.35.4-17]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35, A.4.12]
*> source-format: free
*>---
*> §2023:9.1.13.10: "I-O status =71. An attempt was made to rewrite or write a record to a line sequential file
*> and the record area contains one or more characters not in the implementor-defined character set for the
*> file. The write or rewrite operation was unsuccessful and the record area remains unchanged."
*> The character set is the implementor's, so no character is known to be outside it. The program writes and
*> rewrites a record of three characters with each of the 128 characters of STANDARD-1 between A and B. Either the
*> character is in the set, and the statement is successful (00); or it is not, and then the status is 71 and no
*> other, the record area still holds the three characters, and the file is as it was before the statement: empty after
*> the WRITE, with the line ABC after the REWRITE. The WRITE and the REWRITE of one character have
*> the same outcome, for a file has one set. The REWRITE replaces a line of the same length. 71 is a fatal status,
*> so the USE procedure goes on with the next statement.
*> Fails if one of the statements sets another status (OTHER), if the two differ, if an unsuccessful one changes
*> the record area or puts the record into the file, or if one of the letters and digits is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST71.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
SPECIAL-NAMES.
    ALPHABET ISO-SEQ IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23ST71.DAT" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 ST-W PIC XX VALUE "??".
01 ST-R PIC XX VALUE "??".
01 THREE PIC X(3) VALUE SPACES.
01 PLACE PIC 9(3) VALUE 0.
01 WRONG PIC 9(3) VALUE 0.
01 REFUSED PIC 9(3) VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
USE-P.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    MOVE "A?B" TO THREE
    PERFORM VARYING PLACE FROM 1 BY 1 UNTIL PLACE > 128
        MOVE FUNCTION CHAR (PLACE) TO THREE(2:1)
        PERFORM ONE-CHARACTER
        IF ST-W = "71" AND (THREE(2:1) IS ALPHABETIC OR THREE(2:1) IS NUMERIC)
            ADD 1 TO REFUSED
        END-IF
    END-PERFORM
    IF WRONG = 0
        DISPLAY "WRITE AND REWRITE: 71 WITH THE RECORD AREA, OR 00"
    END-IF
    IF REFUSED = 0
        DISPLAY "LETTERS, DIGITS AND SPACE: 00"
    END-IF
    STOP RUN.
ONE-CHARACTER.
    OPEN OUTPUT F
    MOVE THREE TO F-REC
    WRITE F-REC
    MOVE ST TO ST-W
    PERFORM JUDGE
    CLOSE F
    IF ST-W = "71"
        OPEN INPUT F
        READ F
            AT END CONTINUE
            NOT AT END
                ADD 1 TO WRONG
                DISPLAY "THE REFUSED RECORD IS WRITTEN"
        END-READ
        CLOSE F
    END-IF
    OPEN OUTPUT F
    MOVE "ABC" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN I-O F
    READ F AT END DISPLAY "NO LINE" END-READ
    MOVE THREE TO F-REC
    REWRITE F-REC
    MOVE ST TO ST-R
    PERFORM JUDGE
    CLOSE F
    IF ST-R = "71"
        OPEN INPUT F
        READ F AT END MOVE "???" TO F-REC END-READ
        IF F-REC NOT = "ABC"
            ADD 1 TO WRONG
            DISPLAY "THE LINE HAS CHANGED"
        END-IF
        CLOSE F
    END-IF
    IF ST-W NOT = ST-R
        ADD 1 TO WRONG
        DISPLAY "WRITE " ST-W " REWRITE " ST-R
    END-IF.
JUDGE.
    IF ST NOT = "00" AND ST NOT = "71"
        ADD 1 TO WRONG
        DISPLAY "OTHER " ST
    END-IF
    IF ST = "71" AND F-REC NOT = THREE
        ADD 1 TO WRONG
        DISPLAY "THE RECORD AREA HAS CHANGED"
    END-IF.
