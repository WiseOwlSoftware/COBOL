*>--- conformance-case
*> id: scr-dump-overlap-later-item-on-top
*> rules: [GR-14.9.11.4-13, GR-14.9.11.4-19, 2014-GR-14.9.10.3-13, 2014-GR-14.9.10.3-19, 2002-GR-14.8.10.3-12,
*>     2002-GR-14.8.10.3-18]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-overlap-later-item-on-top.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.11.4 GR13: the transfer takes place "in the order that the screen items are specified within
*> screen-name-1", and when two items overlap the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist. So
*> BB, the later item, covers columns 3 and 4 of AAAAA. GR19: when the condition exists "the execution of the
*> DISPLAY statement continues as described for that exception condition and upon completion, the execution of the
*> DISPLAY statement is considered unsuccessful": the screen is drawn and ON EXCEPTION runs. Checking for EC-SCREEN
*> is enabled by the TURN directive.
*> A compiler that draws the earlier item last shows AAAAA; one that stops at the overlap draws less; one that does
*> not set the condition prints NONE.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SDOVERLP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-R PIC X(7) VALUE "?".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "AAAAA".
    05  LINE 1 COLUMN 3 VALUE "BB".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "OVERLAP" TO WS-R
        NOT ON EXCEPTION MOVE "NONE" TO WS-R
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY=" WS-R DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
