*>--- conformance-case
*> id: scr-show-column-in-an-accept
*> rules: [2002-GR-13.16.14.3-13, 2014-GR-13.18.14.3-13, GR-13.18.14.4-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-column-in-an-accept.in
*> source-format: free
*>---
*> §2002:13.16.14.3 GR13: "The COLUMN clause specifies the column in which the leftmost character of the screen item
*> is to appear on the screen during the execution of an ACCEPT screen or a DISPLAY screen statement. Positioning of
*> the screen record and within the screen record appears the same on the terminal display regardless of whether the
*> whole screen record or just a portion of it is referenced in an ACCEPT screen or a DISPLAY screen statement." The
*> test shows it for the ACCEPT; scr-show-column-of-the-leftmost-character has the DISPLAY.
*> The position of an input item is read from the cursor locator: it holds zeros, no position of an input item, so
*> the cursor starts at the first input item (§2002:14.8.1.3 GR18), the enter key ends the ACCEPT with no other key,
*> and the locator gets the line and the column of the cursor (§2002:14.8.1.3 GR23).
*> S1 has an item of three characters with LINE 2 COLUMN 5: 002005. S2 has the literal ABCD in line 3, columns 1 to
*> 4, and then the group G2, whose input item has COLUMN PLUS 3: line 3 column 7. ACCEPT S2 gives 003007, and ACCEPT
*> G2, which names the group alone, gives the same. A compiler that puts another character than the leftmost one in
*> the column gives 002003 or 002004 for S1, and one that places the group as a record of its own gives another
*> position for G2.
*> The later texts have the same rule: §2014:13.18.14.3 GR13, §2023:13.18.14.4 GR13.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY007.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  P1 PIC 9(6) VALUE ZERO.
01  P2 PIC 9(6) VALUE ZERO.
01  P3 PIC 9(6) VALUE ZERO.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 5 PIC X(3) USING WS-A.
01  S2.
    05  LINE 3 COLUMN 1 VALUE "ABCD".
    05  G2.
        10  COLUMN PLUS 3 PIC X(3) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE ZERO TO WS-CUR
    ACCEPT S1 END-ACCEPT
    MOVE WS-CUR TO P1
    MOVE ZERO TO WS-CUR
    ACCEPT S2 END-ACCEPT
    MOVE WS-CUR TO P2
    MOVE ZERO TO WS-CUR
    ACCEPT G2 END-ACCEPT
    MOVE WS-CUR TO P3
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM WITH COLUMN 5=" P1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM OF THE GROUP, WHOLE RECORD=" P2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM OF THE GROUP, GROUP ALONE=" P3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
