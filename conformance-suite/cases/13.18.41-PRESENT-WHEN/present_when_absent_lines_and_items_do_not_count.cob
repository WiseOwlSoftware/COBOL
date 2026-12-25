*>--- conformance-case
*> id: present_when_absent_lines_and_items_do_not_count
*> rules: [2002-GR-13.16.39.3-2, 2014-GR-13.18.41.3-2, GR-13.18.41.4-2,
*>    2014-GR-13.18.41.3-3, GR-13.18.41.4-3]
*> accept: {from: 2002}
*> requires: [A.4.11, A.1-159, A.1-159-page]
*> source-format: free
*>---
*> §2023:13.18.41.4 GR2: "condition-1 of each PRESENT WHEN clause is
*> evaluated before the processing of any LINE clauses for the report
*> group." §2023:13.18.41.4 GR3 c): "The rules preventing trailing relative
*> lines in the report group from exceeding the report group's lower limit
*> are not applied to lines associated with absent data items." GR3 d):
*> "The page fit test for body groups disregards all lines associated with
*> absent data items." GR3 f): "The rules preventing trailing relative
*> printable items in the line from exceeding the page width are not
*> applied to items associated with absent data items." The rules are GR2
*> and GR3 of §2014:13.18.41.3 and §2002:13.16.39.3 too.
*> A page has 10 lines, a body group fits up to line 5 and a line has 20
*> columns. Each line prints its page and its line number.
*> FIT is at line 3 of page 1 with an absent line at 6: a compiler that
*> counts it goes to page 2.
*> LIM has line 4 and two relative lines after it, one absent. With both it
*> reaches line 6, past the lower limit on every page; with the present one
*> it ends at line 5. A compiler that counts the absent line prints LAST at
*> line 6 or on another page, or refuses the group.
*> WID has two relative items after column 16, one absent. With both the
*> line has 24 columns; with the present one it ends at column 20.
*> ORD has a true condition when GENERATE starts. It goes to page 2, whose
*> page heading has a declarative that makes the condition false. The
*> condition is evaluated first, so the item is there: a compiler that
*> evaluates it when it comes to the item prints ORD without ITEM.
IDENTIFICATION DIVISION.
PROGRAM-ID. PRSWABS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PRSWABS.TXT".
    SELECT CHK ASSIGN TO "PRSWABS.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  K PIC 9 VALUE 1.
01  WS-EOF PIC X VALUE "N".
01  WS-I PIC 999 VALUE 0.
01  WS-LINE PIC X(20) VALUE SPACES.
REPORT SECTION.
RD  R PAGE LIMIT IS 10 LINES 20 COLUMNS HEADING 1 FIRST DETAIL 2 LAST DETAIL 5.
01  PGH TYPE PAGE HEADING LINE 1.
    03  COLUMN 1 PIC X(4) VALUE "HEAD".
    03  COLUMN 10 PIC 9 SOURCE PAGE-COUNTER.
    03  COLUMN 12 PIC 9 SOURCE LINE-COUNTER.
01  WID TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC X(3) VALUE "WID".
    03  COLUMN 10 PIC 9 SOURCE PAGE-COUNTER.
    03  COLUMN 12 PIC 9 SOURCE LINE-COUNTER.
    03  COLUMN 15 PIC X(2) VALUE "TO".
    03  COLUMN PLUS 2 PIC X(3) VALUE "ALL" PRESENT WHEN K = 9.
    03  COLUMN PLUS 2 PIC X(3) VALUE "END" PRESENT WHEN K = 1.
01  FIT TYPE DETAIL.
    03  LINE PLUS 1.
        05  COLUMN 1 PIC X(3) VALUE "FIT".
        05  COLUMN 10 PIC 9 SOURCE PAGE-COUNTER.
        05  COLUMN 12 PIC 9 SOURCE LINE-COUNTER.
    03  LINE PLUS 3 PRESENT WHEN K = 9.
        05  COLUMN 1 PIC X(4) VALUE "GONE".
01  LIM TYPE DETAIL.
    03  LINE 4.
        05  COLUMN 1 PIC X(3) VALUE "LIM".
        05  COLUMN 10 PIC 9 SOURCE PAGE-COUNTER.
        05  COLUMN 12 PIC 9 SOURCE LINE-COUNTER.
    03  LINE PLUS 1 PRESENT WHEN K = 9.
        05  COLUMN 1 PIC X(4) VALUE "GONE".
    03  LINE PLUS 1 PRESENT WHEN K = 1.
        05  COLUMN 1 PIC X(4) VALUE "LAST".
        05  COLUMN 10 PIC 9 SOURCE PAGE-COUNTER.
        05  COLUMN 12 PIC 9 SOURCE LINE-COUNTER.
01  ORD TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC X(3) VALUE "ORD".
    03  COLUMN 5 PIC X(4) VALUE "ITEM" PRESENT WHEN K = 1.
    03  COLUMN 10 PIC 9 SOURCE PAGE-COUNTER.
    03  COLUMN 12 PIC 9 SOURCE LINE-COUNTER.
PROCEDURE DIVISION.
DECLARATIVES.
BEFORE-HEAD SECTION.
    USE BEFORE REPORTING PGH.
BEFORE-HEAD-P.
    IF PAGE-COUNTER = 2 MOVE 2 TO K END-IF.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    GENERATE WID
    GENERATE FIT
    GENERATE LIM
    GENERATE ORD
    TERMINATE R
    CLOSE PRT
    OPEN INPUT CHK
    PERFORM UNTIL WS-EOF = "Y"
        READ CHK
            AT END MOVE "Y" TO WS-EOF
            NOT AT END PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    CLOSE CHK
    PERFORM SHOW-LINE
    STOP RUN.
TAKE-BYTE.
    IF CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
        PERFORM SHOW-LINE
    ELSE
        ADD 1 TO WS-I
        IF WS-I NOT > 20 MOVE CHK-REC TO WS-LINE (WS-I:1) END-IF
    END-IF.
SHOW-LINE.
    IF WS-LINE NOT = SPACES DISPLAY "[" WS-LINE "]" END-IF
    MOVE SPACES TO WS-LINE
    MOVE 0 TO WS-I.
