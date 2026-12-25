*>--- conformance-case
*> id: scr-show-accept-keyed-decimal-comma
*> rules: [2002-GR-14.8.1.3-22, 2014-GR-14.9.1.3-22, GR-14.9.1.4-22, 2002-AR-15.54.2-3, 2014-AR-15.62.2-5,
*>    AR-15.67.3-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-accept-keyed-decimal-comma.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.3 GR22 a): a numeric screen item is transferred as though by COMPUTE receiving-field = FUNCTION NUMVAL
*> (screen-item). §2002:15.54.2 AR3: "When the DECIMAL-POINT IS COMMA clause is specified, the character comma shall be
*> used in argument-1 instead of the character period to represent the decimal separator".
*> The program has the clause. The operator keys 012,5 into an item of PICTURE 9(3)V99, as many characters as the item
*> has character positions, and the enter key. NUMVAL reads the comma as the decimal separator, so the receiving item
*> holds 12,5 and is shown as 012,50. A compiler that transfers by NUMVAL without the clause's comma, or moves the keys
*> as digits, gives another value.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:14.9.1.3 GR22, §2023:14.9.1.4 GR22, §2014:15.62.2 AR5, §2023:15.67.3 AR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWNUMCM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N1 PIC 9(3)V99 VALUE 7.
01  WS-E1 PIC 999,99.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9(3)V99 TO WS-N1.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-N1 TO WS-E1
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED DECIMAL COMMA=" WS-E1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
