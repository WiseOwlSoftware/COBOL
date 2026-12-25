*>--- conformance-case
*> id: scr-dump-decimal-point-is-comma
*> rules: [GR-14.9.1.4-14, GR-14.9.1.4-20, GR-14.9.1.4-22, 2014-GR-14.9.1.3-14, 2014-GR-14.9.1.3-20,
*>     2002-GR-14.8.1.3-14, 2002-GR-14.8.1.3-20]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-decimal-point-is-comma.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-decimal-point-is-comma.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR22: a numeric item is transferred by COMPUTE with FUNCTION NUMVAL, and §2023:15.67.3: with
*> DECIMAL-POINT IS COMMA "the character comma shall be used in argument-1 instead of the character period to
*> represent the decimal separator". WiseOwl COBOL's determination of the device form (row I4 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14) writes the program's decimal separator. The first
*> ACCEPT shows 12,50 and the enter key alone returns 12,50. In the second the operator keys 07,25 over it: the item
*> receives 7,25.
*> A runtime that shows or reads a period shows 12.50, or refuses the comma.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDCOMMA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3)V99 VALUE 12,5.
01  WS-E PIC ZZ9,99.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9(3)V99 USING WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE WS-N TO WS-E
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST=" WS-E "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    ACCEPT S1
    MOVE WS-N TO WS-E
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND=" WS-E "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
