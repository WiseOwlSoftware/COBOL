*>--- conformance-case
*> id: scr-dump-o-portion-of-a-record-keeps-its-place
*> rules: [GR-13.18.14.4-13, 2014-GR-13.18.14.3-13, 2002-GR-13.16.14.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-portion-of-a-record-keeps-its-place.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-portion-of-a-record-keeps-its-place.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 9x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.14.4 GR13: "The COLUMN clause specifies the column in which the leftmost character of the screen item
*> is to appear on the screen during the execution of an ACCEPT screen or a DISPLAY screen statement. Positioning of
*> the screen record and within the screen record appears the same on the terminal display regardless of whether the
*> whole screen record or just a portion of it is referenced in an ACCEPT screen or a DISPLAY screen statement." In
*> the record, BB starts two columns after AAA, which is outside the group G1 (§2023:13.18.14.4 GR15), CC is at line
*> 2 column 3 and the field F1 follows it. The whole record is displayed at 1,1: AAA BB on line 1, CCxy from column
*> 3 of line 2. The group is displayed with the record at line 3: BB at 3,5 and CCxy from 4,3, the places the whole
*> record would give them, and AAA is not drawn. The field alone is displayed with the record at line 5 column 11:
*> xy at 6,15. It is accepted with the record at line 7 column 2: the operator keys Q at 8,6.
*> A compiler that places the portion from its own first item draws BB at 3,1 or xy at 5,11.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXPORTI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE "xy".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "AAA".
    05  G1.
        10  COLUMN PLUS 2 VALUE "BB".
        10  LINE 2 COLUMN 3 VALUE "CC".
        10  F1 COLUMN PLUS 1 PIC X(2) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY G1 AT LINE 3
    DISPLAY F1 AT LINE 5 COLUMN 11
    ACCEPT F1 AT LINE 7 COLUMN 2
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
