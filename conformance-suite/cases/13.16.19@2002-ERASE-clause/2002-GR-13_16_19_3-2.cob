*>--- conformance-case
*> id: 2002-GR-13_16_19_3-2
*> rules: [2002-GR-13.16.19.3-2, 2014-GR-13.18.21.3-2, GR-13.18.21.4-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_19_3-2.in
*> source-format: free
*>---
*> §2002:13.16.19.3 GR2: "The ERASE clause is ignored during all phases of the execution of an ACCEPT screen
*> statement." The second input item is above the first and has ERASE END OF SCREEN, so clearing from its position
*> would clear the first one. The enter key alone ends the first ACCEPT, and the first item keeps its initial value. In
*> the second ACCEPT both items start as spaces, the first item is keyed before the cursor enters the second, and it
*> keeps the keyed data. ACCEPT transfers the data "from each elementary screen item" (§2002:14.8.1.3 GR22). Two more
*> ACCEPT statements do the same with ERASE END OF LINE: the first item is in column 10 and the second, with the
*> clause, in column 1 of the same line. Fails if the clause is acted on when the second item is shown, or when the
*> cursor enters it, and the first item, cleared that way, is transferred as spaces. The limit: an implementation that
*> clears the picture on the terminal alone passes. The standard input holds the keys of the operator; a line end is
*> the enter key.
*> The later texts have the same rule: §2014:13.18.21.3 GR2, §2023:13.18.21.4 GR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. ERASEACC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "AAA".
01  WS-B PIC X(3) VALUE "BBB".
01  WS-A1 PIC X(3) VALUE "???".
01  WS-C PIC X(3) VALUE "CCC".
01  WS-D PIC X(3) VALUE "DDD".
01  WS-C1 PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 1 PIC X(3) USING WS-A AUTO.
    05  LINE 1 COLUMN 1 ERASE END OF SCREEN PIC X(3) USING WS-B.
01  S2.
    05  LINE 1 COLUMN 10 PIC X(3) USING WS-C AUTO.
    05  LINE 1 COLUMN 1 ERASE END OF LINE PIC X(3) USING WS-D.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-A TO WS-A1
    MOVE SPACES TO WS-A WS-B
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    MOVE WS-C TO WS-C1
    MOVE SPACES TO WS-C WS-D
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "INITIAL VALUE KEPT=" WS-A1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED DATA KEPT=" WS-A " " WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INITIAL VALUE KEPT, END OF LINE=" WS-C1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED DATA KEPT, END OF LINE=" WS-C " " WS-D "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
