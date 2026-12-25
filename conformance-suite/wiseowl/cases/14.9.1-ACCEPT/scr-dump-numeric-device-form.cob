*>--- conformance-case
*> id: scr-dump-numeric-device-form
*> rules: [GR-14.9.1.4-14, GR-14.9.1.4-22, 2014-GR-14.9.1.3-14, 2002-GR-14.8.1.3-14]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-numeric-device-form.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-numeric-device-form.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 8x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR14: "Any conversion of data required between the hardware device and the data items referenced
*> in screen-name-1 is defined by the implementor." WiseOwl COBOL's determination (row I4 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14): a numeric item appears as an argument of NUMVAL, its
*> digits with the decimal separator before the decimal places and a leading minus sign when negative, right-aligned
*> in the item's character positions; leading zeros of the integer part are dropped only as far as the form needs to
*> fit, and a form that still does not fit shows asterisks. So 42 in 9(3) is 042; 12.50 in 9(3)V99, five positions,
*> is 12.50 and 2.50 is 02.50; 123.45 does not fit and is five asterisks; -7 in S9(3), three positions, is -07, and
*> with SIGN LEADING SEPARATE, four positions, -007. GR22: a numeric item is transferred by COMPUTE with FUNCTION
*> NUMVAL; a field the operator did not change stands for the whole device form of its value, so every item keeps
*> its value, the one shown as asterisks too.
*> A runtime that shows the stored digits (01250, 12345), or reads the field's visible characters back, shows
*> another screen or changes a value.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDNUMDEV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-1 PIC 9(3) VALUE 42.
01  WS-2 PIC 9(3)V99 VALUE 12.5.
01  WS-3 PIC 9(3)V99 VALUE 2.5.
01  WS-4 PIC 9(3)V99 VALUE 123.45.
01  WS-5 PIC S9(3) VALUE -7.
01  WS-6 PIC S9(3) SIGN LEADING SEPARATE VALUE -7.
01  WS-E1 PIC ZZ9.
01  WS-E2 PIC ZZ9.99.
01  WS-E3 PIC ZZ9.99.
01  WS-E4 PIC ZZ9.99.
01  WS-E5 PIC -ZZ9.
01  WS-E6 PIC -ZZ9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9(3) USING WS-1.
    05  LINE 2 COLUMN 1 PIC 9(3)V99 USING WS-2.
    05  LINE 3 COLUMN 1 PIC 9(3)V99 USING WS-3.
    05  LINE 4 COLUMN 1 PIC 9(3)V99 USING WS-4.
    05  LINE 5 COLUMN 1 PIC S9(3) USING WS-5.
    05  LINE 6 COLUMN 1 PIC S9(3) SIGN LEADING SEPARATE USING WS-6.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE WS-1 TO WS-E1
    MOVE WS-2 TO WS-E2
    MOVE WS-3 TO WS-E3
    MOVE WS-4 TO WS-E4
    MOVE WS-5 TO WS-E5
    MOVE WS-6 TO WS-E6
    MOVE SPACES TO RESULT-LINE
    STRING WS-E1 "/" WS-E2 "/" WS-E3 "/" WS-E4 "/" WS-E5 "/" WS-E6 "/" DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
