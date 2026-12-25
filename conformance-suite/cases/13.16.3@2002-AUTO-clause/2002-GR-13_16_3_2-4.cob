*>--- conformance-case
*> id: 2002-GR-13_16_3_2-4
*> rules: [2002-GR-13.16.3.2-4, 2014-GR-13.18.3.2-4, GR-13.18.3.3-4, 2002-GR-9.2.6-p1, 2014-GR-9.2.6-p1, GR-9.2.6-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_3_2-4.in
*> source-format: free
*>---
*> §2002:13.16.3.2 GR4: "The AUTO clause causes the cursor to be automatically moved to the next input field declared
*> for the screen item when the last character of the input field whose definition contains this clause has data
*> entered into it." The keys are ABCDEF and the enter key. ABC fills the first item, the cursor passes the output
*> item that is declared between the two input items, and DEF is entered into the last one. A compiler that leaves
*> the cursor in the first item, or moves it before the last character is keyed, shows other contents. The standard
*> input holds the keys of the operator; a line end is the enter key.
*> §2002:9.2.6 p1 (§2014:9.2.6 p1, §2023:9.2.6 p1) says that the cursor may also be moved automatically between the
*> screen items: no key of the operator moves it here, and DEF is in the last item.
*> The later texts have the same rule: §2014:13.18.3.2 GR4, §2023:13.18.3.3 GR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. AUTONEXT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  WS-O PIC X(3) VALUE "OUT".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A AUTO.
    05  LINE 2 COLUMN 1 PIC X(3) FROM WS-O.
    05  LINE 3 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST INPUT FIELD=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT INPUT FIELD=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "OUTPUT ITEM=" WS-O "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
