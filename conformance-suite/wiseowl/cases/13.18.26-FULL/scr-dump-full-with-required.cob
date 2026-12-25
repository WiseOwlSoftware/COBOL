*>--- conformance-case
*> id: scr-dump-full-with-required
*> rules: [GR-13.18.26.3-6, GR-13.18.47.3-6, GR-13.18.26.3-4, GR-13.18.47.3-4, 2014-GR-13.18.26.2-6,
*>     2014-GR-13.18.47.2-6, 2014-GR-13.18.26.2-4, 2014-GR-13.18.47.2-4, 2002-GR-13.16.24.2-6, 2002-GR-13.16.45.2-6,
*>     2002-GR-13.16.24.2-4, 2002-GR-13.16.45.2-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-full-with-required.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-full-with-required.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.47.3 GR6: "The specification of the FULL and REQUIRED clauses together requires that the field be
*> filled entirely before the normal termination key has any effect." In the first ACCEPT the enter key is refused
*> while the field is empty (FULL alone is satisfied by spaces) and again when it holds A alone; after BC it ends
*> the statement. §2023:13.18.26.3 GR4: "For fields that are both input and output, the FULL clause may be satisfied
*> by the contents of the literal or identifier referenced in the FROM or USING clause, as well as operator keyed
*> data" (§2023:13.18.47.3 GR4 says the same of REQUIRED): in the second ACCEPT the field shows XYZ from its USING
*> item and the enter key ends the statement at once.
*> A runtime that takes the first enter key ends the first ACCEPT with spaces; one that counts keyed data only never
*> ends the second, and the input ends (CRT status 9001).
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading of a dump ends with the count of
*> the audio tones the terminal was asked for since the dump before (bell N), when there were any. A refused key
*> sounds one audio tone (WiseOwl COBOL's determination: row I3 of docs/rearchitecture/DESIGN-screen-facility.md
*> section 2.14 and the key table of its section 4.4). The first ACCEPT refuses two enter keys, so its heading
*> counts two audio tones; the second refuses none and its heading has no count.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDFULLRQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(3) VALUE "???".
01  WS-U PIC X(3) VALUE "XYZ".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) FULL REQUIRED TO WS-A.
01  S2.
    05  LINE 2 COLUMN 1 PIC X(3) FULL REQUIRED USING WS-U.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-A ". CRT=" WS-CRT DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "????" TO WS-CRT
    ACCEPT S2
    MOVE SPACES TO RESULT-LINE
    STRING "USING=" WS-U ". CRT=" WS-CRT DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
