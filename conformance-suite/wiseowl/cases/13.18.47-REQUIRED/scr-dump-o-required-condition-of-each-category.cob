*>--- conformance-case
*> id: scr-dump-o-required-condition-of-each-category
*> rules: [GR-13.18.47.3-3, 2014-GR-13.18.47.2-3, 2002-GR-13.16.45.2-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-required-condition-of-each-category.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-required-condition-of-each-category.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 8x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.47.3 GR3: the clause rejects "the terminator keystroke" "unless the required termination condition is
*> satisfied", which it is "if a screen item is alphanumeric or alphanumeric-edited and contains at least one
*> non-space character", "if a screen item is national or national-edited and contains at least one non-space
*> character", "if a screen item is numeric or numeric-edited and contains a nonzero value" and "if a screen item is
*> boolean and contains a nonzero value". Seven ACCEPT statements have one REQUIRED field each, of the seven
*> categories in that order of the rule. In each the enter key is refused first, while the field holds the spaces or
*> zeros of §2023:14.9.1.4 GR13. In the alphanumeric field a keyed space leaves the enter key refused and x ends the
*> statement; in the numeric field and the boolean field a keyed 0 leaves it refused, and 7 or 1 in the last
*> position ends it; a, n, m and 125 end the others.
*> A runtime that takes the first enter key gives each field's keys to the next statement; one that counts a keyed
*> space or a keyed zero as content ends three statements one key early.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading says `, bell N` when N audio
*> tones were asked for since the dump before: one for each refused key (the design's row I3).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXREQCA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-AE PIC X(3) VALUE "???".
01  WS-NA PIC N(2) VALUE N"??".
01  WS-NE PIC N(3) VALUE N"???".
01  WS-NU PIC 9(2) VALUE 55.
01  WS-ED PIC 9(3) VALUE 555.
01  WS-BO PIC 1(2) VALUE B"11".
01  WS-XNA PIC X(2) VALUE "??".
01  WS-XNE PIC X(3) VALUE "???".
01  WS-XBO PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SA.
    05  LINE 1 COLUMN 1 PIC X(3) REQUIRED TO WS-A.
01  SE.
    05  LINE 2 COLUMN 1 PIC XBX REQUIRED TO WS-AE.
01  SN.
    05  LINE 3 COLUMN 1 PIC N(2) REQUIRED TO WS-NA.
01  SM.
    05  LINE 4 COLUMN 1 PIC NBN REQUIRED TO WS-NE.
01  S9.
    05  LINE 5 COLUMN 1 PIC 9(2) REQUIRED TO WS-NU.
01  SZ.
    05  LINE 6 COLUMN 1 PIC ZZ9 REQUIRED TO WS-ED.
01  SB.
    05  LINE 7 COLUMN 1 PIC 1(2) REQUIRED TO WS-BO.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SA
    ACCEPT SE
    ACCEPT SN
    ACCEPT SM
    ACCEPT S9
    ACCEPT SZ
    ACCEPT SB
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A ". AE=" WS-AE ". NU=" WS-NU ". ED=" WS-ED "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    IF WS-NA = N"n "
        MOVE "n " TO WS-XNA
    END-IF
    IF WS-NE = N"m  "
        MOVE "m  " TO WS-XNE
    END-IF
    IF WS-BO = B"01"
        MOVE "01" TO WS-XBO
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "NA=" WS-XNA ". NE=" WS-XNE ". BO=" WS-XBO "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
