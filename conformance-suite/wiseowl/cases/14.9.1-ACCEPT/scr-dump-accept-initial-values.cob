*>--- conformance-case
*> id: scr-dump-accept-initial-values
*> rules: [GR-14.9.1.4-13, GR-14.9.1.4-19, GR-14.9.1.4-18, GR-13.18.61.4-1, GR-13.18.61.4-2,
*>    GR-13.18.63.4-10, 2014-GR-14.9.1.3-19, 2014-GR-14.9.1.3-18, 2014-GR-13.18.61.3-1,
*>    2014-GR-13.18.61.3-2, 2014-GR-13.18.63.3-11, 2002-GR-14.8.1.3-19, 2002-GR-13.16.59.3-1,
*>    2002-GR-13.16.59.3-2, 2002-GR-13.16.61.3-11, 2002-GR-14.8.1.3-18]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-accept-initial-values.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-accept-initial-values.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR13: "Identifiers specified in FROM or USING clauses or literals specified in FROM or VALUE
*> clauses provide the initial values displayed for the associated screen item during execution of an ACCEPT screen
*> statement", and an item with none of them is given spaces or zeros as by a MOVE. GR19: "each screen item is
*> displayed on the terminal screen in accordance with any attributes specified in its screen description entry".
*> GR18 a: the cursor starts at "the start of the first input field", here the USING item on line 2. The operator
*> presses the enter key and nothing else: the screen shows LIT, USED underlined, FROM, spaces for the TO item and
*> 00 for the numeric TO item, and the transfer gives the USING item its own value back, spaces to WS-T and zero to
*> WS-N.
*> A compiler that shows the data item of a TO clause, leaves an item out, or drops the attribute draws another
*> screen; one that does not transfer an untouched field leaves KEEP and 55.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDACCINI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-U PIC X(4) VALUE "USED".
01  WS-F PIC X(4) VALUE "FROM".
01  WS-T PIC X(4) VALUE "KEEP".
01  WS-N PIC 9(2) VALUE 55.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "LIT".
    05  LINE 2 COLUMN 1 PIC X(4) UNDERLINE USING WS-U.
    05  LINE 3 COLUMN 1 PIC X(4) FROM WS-F.
    05  LINE 4 COLUMN 1 PIC X(4) TO WS-T.
    05  LINE 5 COLUMN 1 PIC 9(2) TO WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "U=" WS-U ". T=" WS-T ". N=" WS-N "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
