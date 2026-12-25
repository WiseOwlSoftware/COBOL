*>--- conformance-case
*> id: scr-dump-o-accept-position-evaluated-once
*> rules: [GR-14.9.1.4-15, 2014-GR-14.9.1.3-15, 2002-GR-14.8.1.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-accept-position-evaluated-once.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-accept-position-evaluated-once.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR15: "The LINE and COLUMN phrases give the position on the terminal display screen at which the
*> screen record associated with screen-name-1 is to start", "Each subordinate elementary screen item is located
*> relative to the start of the containing screen record" and "Identifier-3 and identifier-4 are evaluated once at
*> the start of execution of the statement." The two operands of the phrases are the data items the record's two
*> input fields are transferred to. They hold 2 and 5 when the first ACCEPT starts: the fields stand at 2,5 and 2,7
*> and the literal at 3,5. The operator keys 4, the tab key, 9 and the enter key, so the transfer of §2023:14.9.1.4
*> GR22 makes the operands 4 and 9 while the statement executes. The cursor locator, which is set after it
*> (§2023:14.9.1.4 GR23), is line 2 column 7: the place the first evaluation gave the second field. The second
*> ACCEPT evaluates the operands anew: its fields stand at 4,9 and 4,11 and its locator ends as line 4 column 11.
*> A runtime that evaluates an operand again after the transfer reports 004011 for the first statement; one that
*> evaluates them once for the program draws the second record over the first.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXACCON.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-L PIC 9 VALUE 2.
01  WS-C PIC 9 VALUE 5.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9 TO WS-L.
    05  LINE 1 COLUMN 3 PIC 9 TO WS-C.
    05  LINE 2 COLUMN 1 VALUE "END".
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 AT LINE WS-L COLUMN WS-C
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST: L=" WS-L " C=" WS-C " CURSOR=" WS-CUR DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE 0 TO WS-CUR
    ACCEPT S1 AT LINE WS-L COLUMN WS-C
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND: L=" WS-L " C=" WS-C " CURSOR=" WS-CUR DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
