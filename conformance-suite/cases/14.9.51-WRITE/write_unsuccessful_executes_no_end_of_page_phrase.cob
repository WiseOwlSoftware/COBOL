*>--- conformance-case
*> id: write_unsuccessful_executes_no_end_of_page_phrase
*> rules: [GR-14.9.51.4-28, 2002-GR-14.8.47.3-24, 2014-GR-14.9.47.3-25,
*>    GR-9.1.12-p1]
*> accept: {from: 2002}
*> requires: [A.4.11, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR28: "If, during the successful execution of a WRITE statement with the NOT END-OF-PAGE phrase, the
*> end-of-page condition does not occur, then" control goes to that phrase. The first WRITE has a record of 7 characters
*> where the RECORD clause allows 2 to 6: it is unsuccessful with the I-O status 44 (GR14), so neither END-OF-PAGE phrase
*> is executed. The second has 4 characters and is the second line of a page body of five lines: NOT END-OF-PAGE.
*> The action after a fatal status is the implementor's (§2023:9.1.13), so the USE procedure leaves by RESUME.
*> Fails if the NOT phrase is executed whenever no end-of-page condition arose: NOT EOP 1 is then displayed.
IDENTIFICATION DIVISION.
PROGRAM-ID. WUNEOP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "wuneop.prt"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS DEPENDING ON LEN
    LINAGE IS 5 LINES.
01 R PIC X(6).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 LEN PIC 9.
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
    MOVE "ABCDEF" TO R
    MOVE 7 TO LEN
    DISPLAY "7 CHARACTERS"
    WRITE R
        AT END-OF-PAGE DISPLAY "EOP 1"
        NOT AT END-OF-PAGE DISPLAY "NOT EOP 1"
    END-WRITE
    MOVE "ABCDEF" TO R
    MOVE 4 TO LEN
    DISPLAY "4 CHARACTERS"
    WRITE R
        AT END-OF-PAGE DISPLAY "EOP 2"
        NOT AT END-OF-PAGE DISPLAY "NOT EOP 2"
    END-WRITE
    DISPLAY "STATUS " FS
    CLOSE F
    STOP RUN.
