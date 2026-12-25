*>--- conformance-case
*> id: scr-dump-o-accept-sequence-of-events
*> rules: [GR-14.9.1.1-p3, 2014-GR-14.9.1-p3, 2002-GR-14.8.1-p2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-accept-sequence-of-events.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-accept-sequence-of-events.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.1: "The execution of a screen format ACCEPT statement causes the following sequence of events":
*> "Specified or default initial values are moved to the input fields of the screen", "The screen is displayed with
*> the specified attributes on the terminal display screen at the specified or default location", "The cursor is
*> positioned to the specified or default input field", "The operator is given the opportunity to modify the
*> elementary input screen items", "If inconsistent data is entered by the operator, the implementation may prompt
*> the operator to correct the data or it may set an exception condition to exist", "The contents of the screen
*> items that are consistent with their descriptions are moved to the specified destination fields", "The line and
*> column of the cursor when input terminates are placed into the data item referenced in the CURSOR clause, if
*> any", "Appropriate statements in the ON EXCEPTION or NOT ON EXCEPTION clauses, if any, are executed". The record
*> is accepted at line 2 column 3. Its first field shows INIT, the value of its USING item, underlined; the cursor
*> starts there, since the locator holds no position (§2023:14.9.1.4 GR18), and the key A makes it ANIT. After the
*> tab key B goes into the second field, which showed spaces. In the numeric field, which showed 00, the key x is
*> refused with an audio tone (the prompt of WiseOwl COBOL, row I3 of docs/rearchitecture/DESIGN-screen-facility.md
*> section 2.14) and 42 is keyed. The enter key ends the statement. The line is printed by the NOT ON EXCEPTION
*> phrase: the three data items and the cursor locator already hold the results when it runs.
*> A runtime that runs the phrase before the transfer or before the locator is set prints INIT, KEEP, 55 or 000000
*> there.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading says `, bell N` when N audio
*> tones were asked for since the dump before: one for each refused key (the design's row I3).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXACCSQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-U PIC X(4) VALUE "INIT".
01  WS-T PIC X(4) VALUE "KEEP".
01  WS-N PIC 9(2) VALUE 55.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 UNDERLINE PIC X(4) USING WS-U.
    05  LINE 2 COLUMN 1 PIC X(4) TO WS-T.
    05  LINE 3 COLUMN 1 PIC 9(2) TO WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 AT LINE 2 COLUMN 3
        ON EXCEPTION
            DISPLAY RESULT-GAP
            DISPLAY "ON EXCEPTION"
        NOT ON EXCEPTION
            MOVE SPACES TO RESULT-LINE
            STRING "NOT ON EXCEPTION: U=" WS-U " T=" WS-T " N=" WS-N " CURSOR=" WS-CUR DELIMITED BY SIZE INTO RESULT-LINE
            DISPLAY RESULT-GAP
            DISPLAY RESULT-LINE
    END-ACCEPT
    STOP RUN.
