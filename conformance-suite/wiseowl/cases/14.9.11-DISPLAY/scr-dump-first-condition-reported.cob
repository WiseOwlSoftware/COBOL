*>--- conformance-case
*> id: scr-dump-first-condition-reported
*> rules: [GR-14.9.11.4-19, GR-13.18.14.4-18, GR-13.18.35.4-14, 2014-GR-14.9.10.3-19, 2014-GR-13.18.14.3-18,
*>     2014-GR-13.18.35.3-14, 2002-GR-14.8.10.3-18, 2002-GR-13.16.14.3-18, 2002-GR-13.16.33.3-14]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-first-condition-reported.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.14.4 GR18: for a column number of zero "the EC-SCREEN-STARTING-COLUMN exception condition is set to
*> exist and the results are as if 1 were specified for the column number" (A is drawn at 1,1). §2023:13.18.35.4
*> GR14: for a line number of zero "the EC-SCREEN-LINE-NUMBER exception condition is set to exist and that screen
*> item does not take part" (B is not drawn). §2023:14.9.11.4 GR19: the DISPLAY is then unsuccessful and ON
*> EXCEPTION runs. The text does not say which of the two the last exception status is; WiseOwl COBOL's
*> determination (row U7 of docs/rearchitecture/DESIGN-screen-facility.md section 2.14): the first detected in the
*> order of the entries, here the starting column's.
*> A runtime that reports the last condition prints EC-SCREEN-LINE-NUMBER; one that draws B, or does not draw A,
*> writes another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SDFIRSTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-ZERO PIC 9 VALUE 0.
01  WS-S PIC X(31) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN WS-ZERO VALUE "A".
    05  LINE WS-ZERO COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO WS-S
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "STATUS=" WS-S DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
