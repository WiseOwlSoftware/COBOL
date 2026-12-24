*>--- conformance-case
*> id: 2002-GR-9_2_6-p1
*> rules: [2002-GR-9.2.6-p1, 2014-GR-9.2.6-p1, GR-9.2.6-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-9_2_6-p1.in
*> source-format: free
*>---
*> §2002:9.2.6 p1: "The screen item in which the cursor is located is the current screen item. Any data keyed by the
*> operator is assigned to the current screen item and might cause the display of the current screen item to change."
*> The CURSOR clause puts the cursor in the second of three input items, the current one empty and the others with
*> data. The operator keys XYZ, which fills the item, and the enter key. The current item has XYZ and the two others
*> keep their data. A compiler that assigns the keys to the first item, or changes an item the cursor is not in,
*> shows it. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:9.2.6 p1, §2023:9.2.6 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURRITEM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 002001.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(3) VALUE "AAA".
01  WS-B PIC X(3) VALUE SPACES.
01  WS-C PIC X(3) VALUE "CCC".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) USING WS-B.
    05  LINE 3 COLUMN 1 PIC X(3) USING WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM BEFORE=" WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CURRENT ITEM=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM AFTER=" WS-C DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
