*>--- conformance-case
*> id: scr-show-global-subordinate-screen-name
*> rules: [2002-GR-8.4.5.1.1-p1, 2014-GR-8.4.5.1.1-p1, GR-8.4.6.2.2-p1, 2002-GR-8.3.1.1.1-p2, 2014-GR-8.3.1.1.1-p2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-global-subordinate-screen-name.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.4.5.1.1 p1: "All data-names and screen-names subordinate to a global name are global names." The screen
*> record S1 of the outer program has the GLOBAL clause; its items F1 and F2 do not. The contained program describes no
*> data and accepts F2, a screen-name subordinate to the global record. The keys ABC go to F2 and the enter key ends
*> the ACCEPT, so the outer program finds ABC in WS-B, the item of F2's TO clause, and KEP in WS-A, since F1 is not
*> referenced. A compiler in which the record's name alone is global does not translate the contained program, and one
*> that takes the name F2 for the record accepts F1 too and gives WS-A the keys.
*> §2002:8.3.1.1.1 and §2014:8.3.1.1.1 list screen-name among "The types of user-defined words". S1, F1 and F2 are
*> words the program forms and declares as screen-names, and the statements name them; a compiler that has no
*> screen-name among its user-defined words does not translate the program.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same sentence: §2014:8.4.5.1.1 p1, §2023:8.4.6.2.2 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWGLBO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-B PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 GLOBAL.
    05  F1 LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  F2 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SHWGLBI"
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST ITEM=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND ITEM=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWGLBI.
PROCEDURE DIVISION.
SUB-PARA.
    ACCEPT F2 END-ACCEPT
    GOBACK.
END PROGRAM SHWGLBI.
END PROGRAM SHWGLBO.
