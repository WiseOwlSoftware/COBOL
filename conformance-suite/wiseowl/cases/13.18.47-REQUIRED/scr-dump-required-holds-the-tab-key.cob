*>--- conformance-case
*> id: scr-dump-required-holds-the-tab-key
*> rules: [GR-13.18.47.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-required-holds-the-tab-key.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-required-holds-the-tab-key.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.47.3 GR3: "The effect of the REQUIRED clause is to reject the terminator keystroke and any other
*> cursor-moving keystrokes that would cause the cursor to move to another screen item unless the required
*> termination condition is satisfied." The cursor starts in the REQUIRED field, which is empty. The tab key (the
*> key that goes to the next input field, row I8 of docs/rearchitecture/DESIGN-screen-facility.md section 2.14) is
*> refused; A is keyed there; the tab key then moves to the second field, where B is keyed.
*> A runtime that lets the first tab key through keys A into the second field and B into the first.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading of a dump ends with the count of
*> the audio tones the terminal was asked for since the dump before (bell N), when there were any. A refused key
*> sounds one audio tone (WiseOwl COBOL's determination: row I3 of docs/rearchitecture/DESIGN-screen-facility.md
*> section 2.14 and the key table of its section 4.4). One tab key is refused, so the heading counts one audio tone.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDREQTAB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE "??".
01  WS-B PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) REQUIRED TO WS-A.
    05  LINE 2 COLUMN 1 PIC X(2) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A ". B=" WS-B "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
