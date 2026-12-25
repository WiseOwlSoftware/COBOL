*>--- conformance-case
*> id: 2002-GR-9_2_4-p4
*> rules: [2002-GR-9.2.4-p4, 2014-GR-9.2.4-p4, GR-9.2.4-p4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-9_2_4-p4.in
*> source-format: free
*>---
*> §2002:9.2.4 p4: "During execution of an ACCEPT screen statement, the cursor is initially positioned at the first
*> elementary screen item in the screen description entry whose specification includes a TO or USING phrase, unless
*> the CURSOR clause is specified in the SPECIAL-NAMES paragraph, in which case the cursor is positioned as specified
*> in that clause." The program has no CURSOR clause. A VALUE item and a FROM item are described before the two input
*> items, and the second input item is above the first on the screen. XY goes to the input item that is described
*> first. A compiler that starts at the top of the screen puts it into the other one. The tests 2002-GR-14_8_1_3-18
*> and 2002-GR-12_2_6_3-15 have the CURSOR clause. The standard input holds the keys of the operator; a line end is
*> the enter key.
*> S2 has an item with TO in line 5 and after it one with USING in line 3. PQ goes to the item with TO, the first
*> described; a compiler that looks for the first item with USING puts it into the other one.
*> The later texts have the same rule: §2014:9.2.4 p4, §2023:9.2.4 p4.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURFIRST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-O PIC X(4) VALUE "OUT".
01  WS-A PIC X(4) VALUE SPACES.
01  WS-B PIC X(4) VALUE SPACES.
01  WS-C PIC X(4) VALUE "????".
01  WS-D PIC X(4) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "TITLE".
    05  LINE 2 COLUMN 1 PIC X(4) FROM WS-O.
    05  LINE 5 COLUMN 1 PIC X(4) USING WS-A.
    05  LINE 3 COLUMN 1 PIC X(4) USING WS-B.
01  S2.
    05  LINE 5 COLUMN 1 PIC X(4) TO WS-C.
    05  LINE 3 COLUMN 1 PIC X(4) USING WS-D.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "DESCRIBED FIRST=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DESCRIBED SECOND=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TO, DESCRIBED FIRST=" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USING, DESCRIBED SECOND=" WS-D "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
