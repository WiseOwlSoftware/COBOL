*>--- conformance-case
*> id: scr-dump-truncated-input-item
*> rules: [GR-13.18.14.4-19, GR-14.9.1.4-22, 2014-GR-13.18.14.3-19]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-truncated-input-item.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-truncated-input-item.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 4x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.14.4 GR19: "the field is truncated at the end of the line". The text says no more of an input item;
*> WiseOwl COBOL's determination (row U8 of docs/rearchitecture/DESIGN-screen-facility.md section 2.14): only the
*> visible positions can be keyed, the rest keeps its initial value, and the whole field is transferred. On a
*> terminal of 10 columns the item of five positions at column 8 shows ABC. The operator keys xy and the enter key:
*> the screen shows xyC and the data item receives xyCDE.
*> A runtime that transfers the visible part alone gives xyC and two spaces; one that wraps the field shows DE on
*> line 2.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDTRUNIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(5) VALUE "ABCDE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 8 PIC X(5) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
