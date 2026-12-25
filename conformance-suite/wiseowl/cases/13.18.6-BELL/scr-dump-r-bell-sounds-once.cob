*>--- conformance-case
*> id: scr-dump-r-bell-sounds-once
*> rules: [GR-13.18.6.3-1, 2014-GR-13.18.6.2-1, 2002-GR-13.16.6.2-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-r-bell-sounds-once.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-r-bell-sounds-once.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 4x20}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.6.3 GR1: the clause "results in the audio tone sounding when the screen item in which it is specified
*> is processed during the execution of a DISPLAY screen statement. The audio tone sounds once at the start of the
*> execution of the DISPLAY screen statement regardless of how many entries specify the clause." The DISPLAY of R1,
*> whose two items both write BELL, sounds one tone. The DISPLAY of QUIET-ITEM sounds none: the entry with the
*> clause, LOUD-ITEM, is in the same record and is not processed. The DISPLAY of LOUD-ITEM sounds one, and the
*> DISPLAY of R3, which has no BELL clause, none. The rule names the DISPLAY screen statement alone, so the ACCEPT
*> of R4, whose input item writes BELL, sounds none while the operator keys OK and the enter key.
*> A runtime that sounds a tone for each entry counts two in the first heading; one that sounds for the record
*> whatever item the statement names counts one in the second; one that sounds in an ACCEPT counts one in the last.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading of a dump ends with the count of
*> the audio tones the terminal was asked for since the dump before (bell N), when there were any. BELL is a sound
*> and no rendition of the characters, so an item that writes it has no run. After a DISPLAY screen statement the
*> cursor stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDRBELL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 1 BELL VALUE "AB".
    05  LINE 1 COLUMN 4 BELL VALUE "CD".
01  R2.
    05  QUIET-ITEM LINE 2 COLUMN 1 VALUE "EF".
    05  LOUD-ITEM LINE 2 COLUMN 4 BELL VALUE "GH".
01  R3.
    05  LINE 3 COLUMN 1 VALUE "IJ".
01  R4.
    05  LINE 4 COLUMN 1 BELL PIC X(2) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    DISPLAY QUIET-ITEM
    DISPLAY LOUD-ITEM
    DISPLAY R3
    ACCEPT R4
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
