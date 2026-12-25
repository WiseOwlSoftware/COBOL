*>--- conformance-case
*> id: scr-dump-o-last-column-and-the-column-after-it
*> rules: [GR-13.18.14.4-19, GR-14.6.13.1.6-T13.131, 2014-GR-13.18.14.3-19, 2014-GR-14.6.12.1.5-T14.106,
*>     2002-GR-13.16.14.3-19, 2002-GR-14.5.12.1.5-T14.95]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-dump-o-last-column-and-the-column-after-it.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-last-column-and-the-column-after-it.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 5x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.14.4 GR19: "If the explicit or implicit column number of the first character of the screen item
*> exceeds the number of columns available for a terminal, the EC-SCREEN-STARTING-COLUMN exception condition is set
*> to exist and that screen item does not take part in the execution of the ACCEPT screen or DISPLAY screen
*> statement. Otherwise, if the starting column and length of a screen item are such that the field would extend
*> outside the end of the terminal line, the EC-SCREEN-ITEM-TRUNCATED exception condition is set to exist and the
*> field is truncated at the end of the line." §2023:14.6.13.1.6 Table 13 names the second "Screen field too long
*> for line". The terminal has 10 columns (WISEOWL_COBOL_TERMINAL_SIZE; row I12 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14) and checking for EC-SCREEN is on. R1: two characters
*> at column 9 end in the last column, and no condition exists. R2: three characters at column 9 show two, with
*> EC-SCREEN-ITEM-TRUNCATED. R3: one character at column 10 is drawn, with no condition. R4: an item at column 11 is
*> not drawn, with EC-SCREEN-STARTING-COLUMN. R5: the item J has no LINE and no COLUMN clause and follows HI, which
*> ends in column 10, so its implicit column is 11 and it is not drawn. R6 is accepted: its second input field
*> starts at column 11 and takes no part, so the tab key finds no other field, m is keyed over k in the first, and
*> the second data item keeps its value. Each record ends with a mark at the start of its line, which is the last
*> character drawn.
*> A runtime that wraps or draws an item at the edge, sets a condition for an item that fits, or lets the field at
*> column 11 take the key prints other lines or draws another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXCOLEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-S PIC X(31).
01  WS-A PIC X(2) VALUE "??".
01  WS-B PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 9 VALUE "AB".
    05  LINE 1 COLUMN 1 VALUE "1".
01  R2.
    05  LINE 2 COLUMN 9 VALUE "CDE".
    05  LINE 2 COLUMN 1 VALUE "2".
01  R3.
    05  LINE 3 COLUMN 10 VALUE "F".
    05  LINE 3 COLUMN 1 VALUE "3".
01  R4.
    05  LINE 4 COLUMN 11 VALUE "G".
    05  LINE 4 COLUMN 1 VALUE "4".
01  R5.
    05  LINE 4 COLUMN 9 VALUE "HI".
    05  VALUE "J".
    05  LINE 4 COLUMN 2 VALUE "5".
01  R6.
    05  LINE 5 COLUMN 1 PIC X(2) TO WS-A.
    05  LINE 5 COLUMN 11 PIC X(2) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "NONE" TO WS-S
    DISPLAY R1
        ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO WS-S
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "R1 " WS-S DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "NONE" TO WS-S
    DISPLAY R2
        ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO WS-S
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "R2 " WS-S DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "NONE" TO WS-S
    DISPLAY R3
        ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO WS-S
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "R3 " WS-S DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "NONE" TO WS-S
    DISPLAY R4
        ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO WS-S
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "R4 " WS-S DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "NONE" TO WS-S
    DISPLAY R5
        ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO WS-S
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "R5 " WS-S DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "NONE" TO WS-S
    ACCEPT R6
        ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO WS-S
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "R6 " DELIMITED BY SIZE WS-S DELIMITED BY SPACE " A=" WS-A ". B=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
