*>--- conformance-case
*> id: scr-dump-full-and-required
*> rules: [GR-13.18.26.3-3, GR-13.18.26.3-5, GR-13.18.47.3-3, 2014-GR-13.18.26.2-5, 2002-GR-13.16.24.2-3,
*>     2002-GR-13.16.24.2-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-full-and-required.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-full-and-required.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.26.3 GR3: "The effect of the FULL clause is to reject the normal termination key unless that clause
*> is satisfied", for an alphanumeric item when "either the entire item shall contain spaces, or both the first and
*> last character positions shall contain non-space characters". The operator keys A and the enter key, which is
*> refused, then BC and the enter key: the field holds ABC. §2023:13.18.47.3 GR3: REQUIRED rejects "the terminator
*> keystroke" until an alphanumeric item "contains at least one non-space character": the enter key alone is
*> refused, then Q and the enter key end the second ACCEPT. §2023:13.18.26.3 GR5: "The FULL clause shall not be
*> effective if a function key is used to terminate the execution of the ACCEPT statement": Z and F1 (ESC O P in a
*> redirected standard input, CRT status 1001 by row I9 of docs/rearchitecture/DESIGN-screen-facility.md section
*> 2.14) end the third with the field holding Z alone.
*> A runtime that takes the first enter key ends the first ACCEPT with A alone and gives the keys that follow to the
*> next statements; one that applies FULL to F1 never ends the third.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading of a dump ends with the count of
*> the audio tones the terminal was asked for since the dump before (bell N), when there were any. A refused key
*> sounds one audio tone (WiseOwl COBOL's determination: row I3 of docs/rearchitecture/DESIGN-screen-facility.md
*> section 2.14 and the key table of its section 4.4). The first ACCEPT refuses one enter key and the second one, so
*> each of their headings counts one audio tone; the third refuses no key and its heading has no count.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDFULREQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-F PIC X(3) VALUE "???".
01  WS-R PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SF.
    05  LINE 1 COLUMN 1 PIC X(3) FULL TO WS-F.
01  SR.
    05  LINE 2 COLUMN 1 PIC X(3) REQUIRED TO WS-R.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SF
    MOVE SPACES TO RESULT-LINE
    STRING "FULL=" WS-F ". CRT=" WS-CRT DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    ACCEPT SR
    MOVE SPACES TO RESULT-LINE
    STRING "REQUIRED=" WS-R ". CRT=" WS-CRT DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    ACCEPT SF
    MOVE SPACES TO RESULT-LINE
    STRING "FULL AND F1=" WS-F ". CRT=" WS-CRT DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
