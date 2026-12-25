*>--- conformance-case
*> id: scr-show-options-initialize-screen
*> rules: [GR-11.9.10.4-3]
*> accept: {from: 2023}
*> requires: [A.4.2]
*> stdin: scr-show-options-initialize-screen.in
*> source-format: free
*> portable: unverified
*>---
*> §2023:11.9.10.4 GR3: "If SCREEN is specified, all data items in the screen section are initialized as indicated in
*> the rules for initial state." The clause names the screen section alone, with the fill character Z, X"5A". §2023:14.9.1.4
*> GR13: an input item with no FROM, USING or VALUE clause has, in each ACCEPT, the initial value of a MOVE of spaces
*> to it. The operator presses the enter key alone, so WS-A receives the five spaces of the item and not the fill
*> character; WS-B, a working-storage item the clause does not name, keeps its VALUE.
*> A compiler that refuses the SCREEN section in the clause does not translate the program; one that shows the fill
*> character in the item prints ZZZZZ, and one that fills the working-storage section prints Z for A.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWOINI.
OPTIONS.
    INITIALIZE SCREEN SECTION TO X"5A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(5) VALUE "?????".
01  WS-B PIC X VALUE "A".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(5) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM=" WS-A "." WS-B DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
