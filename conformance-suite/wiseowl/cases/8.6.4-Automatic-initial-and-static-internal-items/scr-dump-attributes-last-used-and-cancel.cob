*>--- conformance-case
*> id: scr-dump-attributes-last-used-and-cancel
*> rules: [GR-8.6.4-p2, GR-8.6.4-p3, GR-8.6.4-p6, GR-14.6.2.3.2-L2.4, 2014-GR-8.6.3-p2, 2014-GR-8.6.3-p3,
*>     2014-GR-14.6.2.1.2.1-L2.3, 2014-GR-8.6.3-p6, 2002-GR-8.6.3-p2, 2002-GR-8.6.3-p3, 2002-GR-14.5.2.1.2.1-L2.3,
*>     2002-GR-8.6.3-p6]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-attributes-last-used-and-cancel.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.6.4: "Last-used state means that the content of the data item, file connector, or screen item attribute
*> is that of the last time it was modified", and "screen item attributes in a source element that is not an initial
*> program are treated as static items". §2023:14.6.2.3.2, of the initial state of a runtime element: "The
*> attributes of screen items are set as specified in the screen description entry." The called program shows its
*> item and then turns UNDERLINE on for it. At the first call the item is as its entry says, with no attribute; at
*> the second it is underlined, since the setting is that of the last time it was modified; after CANCEL the program
*> is in its initial state and the third call shows the item with no attribute again.
*> A runtime that forgets the setting between calls writes no run in the second dump; one that keeps it through
*> CANCEL writes one in the third.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDATTST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SDATTSB"
    CALL "SDATTSB"
    CANCEL "SDATTSB"
    CALL "SDATTSB"
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
END PROGRAM SDATTST.

IDENTIFICATION DIVISION.
PROGRAM-ID. SDATTSB.
DATA DIVISION.
SCREEN SECTION.
01  S1.
    05  SI LINE 1 COLUMN 1 VALUE "AA".
PROCEDURE DIVISION.
SUB-PARA.
    DISPLAY S1
    SET SI ATTRIBUTE UNDERLINE ON
    GOBACK.
END PROGRAM SDATTSB.
