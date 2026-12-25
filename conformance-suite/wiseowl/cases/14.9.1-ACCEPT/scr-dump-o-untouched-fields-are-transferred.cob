*>--- conformance-case
*> id: scr-dump-o-untouched-fields-are-transferred
*> rules: [GR-14.9.1.4-22, 2014-GR-14.9.1.3-22, 2002-GR-14.8.1.3-22]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-untouched-fields-are-transferred.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-untouched-fields-are-transferred.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 8x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR22: the ACCEPT transfers "each elementary screen item that is subordinate to screen-name-1 and
*> is specified with the TO or USING clause", a numeric item by NUMVAL, a numeric-edited item by NUMVAL-C, and
*> "Otherwise, the data is transferred as if the following statement were executed: MOVE screen-item TO
*> receiving-field". How a value stands on the device is the implementor's (§2023:14.9.1.4 GR14); WiseOwl COBOL's
*> determination (row I4 of docs/rearchitecture/DESIGN-screen-facility.md section 2.14): a numeric item appears as
*> an argument of NUMVAL, right-aligned, with asterisks when its positions cannot hold that form, and a field the
*> operator did not change stands for the whole form of its value. The operator presses the tab key five times, keys
*> 042 into the sixth field and presses the enter key. The numeric TO item was given zeros (§2023:14.9.1.4 GR13) and
*> transfers 0 over 555. The three USING items return 123.45 (shown as asterisks: six characters in five positions),
*> -7 and 2.50. The alphanumeric TO item transfers spaces over KEP, and the keyed field transfers 42.
*> A runtime that transfers only the fields the operator changed leaves 555 and KEP; one that reads the asterisks,
*> or the item's digits without the decimal point, changes 123.45.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXUNTCH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N1 PIC 9(3) VALUE 555.
01  WS-N2 PIC 9(3)V99 VALUE 123.45.
01  WS-N3 PIC S9(3) VALUE -7.
01  WS-N4 PIC 9(3)V99 VALUE 2.5.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-N6 PIC 9(3) VALUE 555.
01  WS-E1 PIC ZZ9.
01  WS-E2 PIC ZZ9.99.
01  WS-E3 PIC -ZZ9.
01  WS-E4 PIC ZZ9.99.
01  WS-E6 PIC ZZ9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9(3) TO WS-N1.
    05  LINE 2 COLUMN 1 PIC 9(3)V99 USING WS-N2.
    05  LINE 3 COLUMN 1 PIC S9(3) USING WS-N3.
    05  LINE 4 COLUMN 1 PIC ZZ9.99 USING WS-N4.
    05  LINE 5 COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 6 COLUMN 1 PIC 9(3) TO WS-N6.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE WS-N1 TO WS-E1
    MOVE WS-N2 TO WS-E2
    MOVE WS-N3 TO WS-E3
    MOVE WS-N4 TO WS-E4
    MOVE WS-N6 TO WS-E6
    MOVE SPACES TO RESULT-LINE
    STRING WS-E1 "/" WS-E2 "/" WS-E3 "/" WS-E4 "/" WS-A "/" WS-E6 "/" DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
