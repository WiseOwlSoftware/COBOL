*>--- conformance-case
*> id: 2002-GR-13_16_45_2-3
*> rules: [2002-GR-13.16.45.2-3, 2014-GR-13.18.47.2-3, GR-13.18.47.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_45_2-3.in
*> source-format: free
*>---
*> §2002:13.16.45.2 GR3: "The effect of the REQUIRED clause is to reject the terminator keystroke and any other
*> cursor-moving keystrokes that would cause the cursor to move to another screen item unless the required
*> termination condition is satisfied." An alphanumeric item satisfies the clause when it "contains at least one
*> non-space character" (§2002:13.16.45.2 GR3). The enter key is rejected in the empty item, and Y and the enter key
*> end the ACCEPT; one character is enough. The item without the clause is left empty. A compiler that ignores the
*> clause ends the first ACCEPT with an empty item, and Y goes to the second. What keys move the cursor is the
*> implementor's, so their rejection is not shown. The standard input holds the keys of the operator; a line end is
*> the enter key.
*> The later texts have the same rule: §2014:13.18.47.2 GR3, §2023:13.18.47.3 GR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. REQREJ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE SPACES.
01  WS-C PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  F1 LINE 1 COLUMN 1 PIC X(3) USING WS-A REQUIRED.
    05  F2 LINE 2 COLUMN 1 PIC X(3) USING WS-B.
    05  F3 LINE 3 COLUMN 1 PIC X(3) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    ACCEPT F3 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "REQUIRED=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NOT REQUIRED=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT=" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
