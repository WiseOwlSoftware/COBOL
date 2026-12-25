*>--- conformance-case
*> id: scr-dump-o-screen-records-items-and-their-data
*> rules: [GR-13.17.1-p1, GR-13.9.1-p1, GR-14.9.11.1-p2, 2014-GR-13.17-p1, 2014-GR-13.9-p1, 2014-GR-14.9.10-p2,
*>     2002-GR-13.15-p1, 2002-GR-13.8-p1, 2002-GR-14.8.10-p2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-screen-records-items-and-their-data.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-screen-records-items-and-their-data.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.17.1: "A screen description entry specifies attributes, behavior, size, and location of a screen item so
*> that it can be referenced by an ACCEPT screen or a DISPLAY screen statement. The screen description entry allows
*> data items to be associated with the screen item so that the contents of the data item are displayed within the
*> screen item or the value keyed into a screen item by the operator is placed in the data item." §2023:13.9.1: "The
*> screen section describes screen records and subordinate screen items." §2023:14.9.11.1: the DISPLAY "causes data
*> associated with a literal or data item that is referenced in a screen item to be made available to the specified
*> screen item and to be displayed on the terminal screen with specified attributes and at the specified position".
*> The section has two records; the first has a literal and a group of three items. The DISPLAY shows the literal
*> underlined at 1,2 and at 2,4 the four characters its entry's size takes of the eight of WS-NAME. The ACCEPT shows
*> them again and takes the keys abcd: the AUTO clause of the first input field moves the cursor to the second when
*> ab fills it (§2023:13.18.3.3 GR4), the first field is highlighted, and the two data items receive ab and cd. The
*> second record then shows at 5,1, in reverse video, the item the program built from them.
*> A compiler that ignores an entry's attribute, size, place or behavior, or does not pass data between the items
*> and the screen, draws another screen or prints another line.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXSCREC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-NAME PIC X(8) VALUE "ABCDEFGH".
01  WS-IN1 PIC X(2) VALUE "??".
01  WS-IN2 PIC X(2) VALUE "??".
01  WS-MSG PIC X(5) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 2 UNDERLINE VALUE "TITLE".
    05  G1.
        10  LINE 2 COLUMN 4 PIC X(4) FROM WS-NAME.
        10  LINE 3 COLUMN 4 PIC X(2) AUTO HIGHLIGHT TO WS-IN1.
        10  LINE 3 COLUMN 8 PIC X(2) TO WS-IN2.
01  R2.
    05  LINE 5 COLUMN 1 REVERSE-VIDEO PIC X(5) FROM WS-MSG.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    ACCEPT R1
    STRING WS-IN1 "/" WS-IN2 DELIMITED BY SIZE INTO WS-MSG
    DISPLAY R2
    MOVE SPACES TO RESULT-LINE
    STRING "IN1=" WS-IN1 ". IN2=" WS-IN2 "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
