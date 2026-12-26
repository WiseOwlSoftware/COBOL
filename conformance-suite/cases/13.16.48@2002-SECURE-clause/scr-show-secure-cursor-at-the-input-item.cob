*>--- conformance-case
*> id: scr-show-secure-cursor-at-the-input-item
*> rules: [2002-GR-13.16.48.2-3, 2014-GR-13.18.50.2-3, GR-13.18.50.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-secure-cursor-at-the-input-item.in
*> source-format: free
*>---
*> §2002:13.16.48.2 GR3: "During the execution of an ACCEPT statement, the cursor will appear at the screen location
*> that corresponds to an input screen item, but any data keyed by the terminal operator will not be displayed." The
*> part shown is the place of the cursor: an input item with the SECURE clause is a place of the cursor like every
*> other input item. The program reads the place back through the CURSOR item (§2002:9.2.5 p2: "the cursor locator is
*> set to indicate the position of the visible cursor at the time the operator presses the terminator key or a
*> function key"). What the terminal displays, and so the rest of the rule, is not compared.
*> ACCEPT S1: the cursor locator holds 000000, no position within an input field, so "the cursor shall be positioned
*> as if the CURSOR clause had not been specified", at "the start of the first input field declared within
*> screen-name-1" (§2002:14.8.1.3 GR18). That field is the SECURE item at line 3, column 5; the enter key alone is
*> pressed there, no data is keyed (so §2002:13.16.48.2 GR4, the movement as data is entered, has no part), and the
*> locator is line 3, column 5.
*> ACCEPT S2: the locator is 000000 again and the cursor starts in the first input item, one character at line 2,
*> column 3, with the AUTO clause. The key Q fills it, and "The AUTO clause causes the cursor to be automatically moved
*> to the next input field declared for the screen item" (§2002:13.16.3.2 GR4): the next input field is the SECURE
*> item at line 4, column 7, where the enter key is pressed. The locator is line 4, column 7, and the first item
*> transferred Q.
*> Fails if a compiler passes over an input item that has the SECURE clause when it places or moves the cursor: the
*> locator is then line 5, column 9 after the first ACCEPT and line 6, column 2 after the second.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:13.18.50.2 GR3, §2023:13.18.50.3 GR3; §2014:9.2.5 p2, §2023:9.2.5 p2;
*> §2014:14.9.1.3 GR18, §2023:14.9.1.4 GR18; §2014:13.18.3.2 GR4, §2023:13.18.3.3 GR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWSECUR.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR.
    05  CUR-LINE PIC 9(3) VALUE 0.
    05  CUR-COLUMN PIC 9(3) VALUE 0.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE SPACES.
01  WS-C PIC X(3) VALUE SPACES.
01  WS-D PIC X VALUE "?".
01  E-LINE PIC ZZ9.
01  E-COLUMN PIC ZZ9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "ID:".
    05  LINE 3 COLUMN 5 PIC X(3) SECURE TO WS-A.
    05  LINE 5 COLUMN 9 PIC X(3) TO WS-C.
01  S2.
    05  LINE 2 COLUMN 3 PIC X AUTO TO WS-D.
    05  LINE 4 COLUMN 7 PIC X(3) SECURE USING WS-B.
    05  LINE 6 COLUMN 2 PIC X(3) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE CUR-LINE TO E-LINE
    MOVE CUR-COLUMN TO E-COLUMN
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST INPUT ITEM IS SECURE: LINE " E-LINE " COLUMN " E-COLUMN
        DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE 0 TO CUR-LINE
    MOVE 0 TO CUR-COLUMN
    ACCEPT S2 END-ACCEPT
    MOVE CUR-LINE TO E-LINE
    MOVE CUR-COLUMN TO E-COLUMN
    MOVE SPACES TO RESULT-LINE
    STRING "AUTO MOVES TO A SECURE ITEM: LINE " E-LINE " COLUMN " E-COLUMN " KEYED=" WS-D "."
        DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
