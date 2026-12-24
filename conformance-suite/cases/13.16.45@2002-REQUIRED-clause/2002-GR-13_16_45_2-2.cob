*>--- conformance-case
*> id: 2002-GR-13_16_45_2-2
*> rules: [2002-GR-13.16.45.2-2, 2014-GR-13.18.47.2-2, GR-13.18.47.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_45_2-2.in
*> source-format: free
*>---
*> §2002:13.16.45.2 GR2: "The REQUIRED clause has no effect until the cursor enters a screen item subject to the
*> REQUIRED clause." An alphanumeric item satisfies the clause when it "contains at least one non-space character"
*> (§2002:13.16.45.2 GR3). The screen has a first item without the clause, where the cursor is (§2002:9.2.4 p4), and
*> an empty REQUIRED item. X and the enter key end the ACCEPT, though the REQUIRED item is empty. A second ACCEPT has
*> the cursor in it: the enter key is rejected and Y and the enter key follow. A compiler that applies the clause to
*> an item the cursor has not entered does not end the first ACCEPT; one that never applies it leaves the item empty.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.47.2 GR2, §2023:13.18.47.3 GR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. REQENT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE SPACES.
01  WS-B1 PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
    05  F2 LINE 2 COLUMN 1 PIC X(3) USING WS-B REQUIRED.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-B TO WS-B1
    ACCEPT F2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST ITEM=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "REQUIRED, NOT ENTERED=" WS-B1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "REQUIRED, ENTERED=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
