*>--- conformance-case
*> id: scr-dump-display-moves-and-edits
*> rules: [GR-14.9.11.4-13, GR-13.18.63.4-10, GR-13.18.25.4-1, GR-13.18.63.1-p1, 2014-GR-14.9.10.3-13,
*>     2014-GR-13.18.63.3-11, 2014-GR-13.18.25.3-1, 2014-GR-13.18.63-p1, 2002-GR-14.8.10.3-12, 2002-GR-13.16.61.3-11,
*>     2002-GR-13.16.23.3-1, 2002-GR-13.16.61-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-display-moves-and-edits.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.11.4 GR13: "The DISPLAY statement causes the transfer of data in accordance with the MOVE statement
*> rules to each elementary screen item that is subordinate to screen-name-1 and is specified with the FROM, USING,
*> or VALUE clause". 12.5 moved to ZZZ9.99 is two spaces and 12.50; AB moved to X(5) is AB and three spaces, and to
*> X(5) JUSTIFIED RIGHT three spaces and AB; the literal 1234 moved to Z,ZZ9 is 1,234; a VALUE literal is shown as
*> it is (§2023:13.18.63.4 GR10).
*> §2023:13.18.63.1: the VALUE clause specifies "the value of report section printable items and screen section
*> displayable items": the V of the last entry is drawn at line 5.
*> A compiler that shows the sending item's characters without the MOVE draws 001250, or AB at the left of the
*> justified item.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDEDIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(4)V99 VALUE 12.5.
01  WS-A PIC X(2) VALUE "AB".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC ZZZ9.99 FROM WS-N.
    05  LINE 2 COLUMN 1 PIC X(5) FROM WS-A.
    05  LINE 2 COLUMN 6 VALUE "|".
    05  LINE 3 COLUMN 1 PIC X(5) JUSTIFIED RIGHT FROM WS-A.
    05  LINE 4 COLUMN 1 PIC Z,ZZ9 FROM 1234.
    05  LINE 5 COLUMN 1 VALUE "V".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
