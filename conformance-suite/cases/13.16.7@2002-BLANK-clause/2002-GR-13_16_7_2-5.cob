*>--- conformance-case
*> id: 2002-GR-13_16_7_2-5
*> rules: [2002-GR-13.16.7.2-5, 2014-GR-13.18.7.2-5, GR-13.18.7.3-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_7_2-5.in
*> source-format: free
*>---
*> §2002:13.16.7.2 GR5: "The BLANK clause is ignored during all phases of the execution of an ACCEPT screen
*> statement." The second of four input items has BLANK SCREEN, and the fourth has BLANK LINE and is on the line of
*> the third. The enter key alone ends the first ACCEPT, and all items keep their initial values. In the second
*> ACCEPT all items start as spaces, each is keyed before the cursor enters the next, and each keeps the keyed data.
*> ACCEPT transfers the data "from each elementary screen item" (§2002:14.8.1.3 GR22). Fails if the clause is acted
*> on when the item is shown, or when the cursor enters it, and an item cleared that way is transferred as spaces.
*> The limit: an implementation that clears the picture on the terminal alone passes. The standard input holds the
*> keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.7.2 GR5, §2023:13.18.7.3 GR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. BLANKACC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "AAA".
01  WS-B PIC X(3) VALUE "BBB".
01  WS-C PIC X(3) VALUE "CCC".
01  WS-D PIC X(3) VALUE "DDD".
01  WS-A1 PIC X(3) VALUE "???".
01  WS-B1 PIC X(3) VALUE "???".
01  WS-C1 PIC X(3) VALUE "???".
01  WS-D1 PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A AUTO.
    05  LINE 2 COLUMN 1 BLANK SCREEN PIC X(3) USING WS-B AUTO.
    05  LINE 3 COLUMN 1 PIC X(3) USING WS-C AUTO.
    05  LINE 3 COLUMN 10 BLANK LINE PIC X(3) USING WS-D.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-A TO WS-A1
    MOVE WS-B TO WS-B1
    MOVE WS-C TO WS-C1
    MOVE WS-D TO WS-D1
    MOVE SPACES TO WS-A WS-B WS-C WS-D
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "INITIAL VALUES KEPT=" WS-A1 " " WS-B1 " " WS-C1 " " WS-D1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED DATA KEPT=" WS-A " " WS-B " " WS-C " " WS-D "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
