*>--- conformance-case
*> id: scr-legal-elementary-item-each-sufficient-clause
*> rules: [2002-SR-13.15.2-7, 2014-SR-13.17.2-7, SR-13.17.3-7]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-elementary-item-each-sufficient-clause.in
*> source-format: free
*>---
*> §2002:13.15.2 SR7: "For an elementary screen item, the associated screen description entry shall include at least
*> one of the following:" a PICTURE clause and a FROM, TO, or USING clause; a PICTURE clause and a VALUE clause with
*> a numeric literal; a VALUE clause specifying an alphanumeric, boolean, or national literal; a BLANK clause; a
*> ERASE clause; a BELL clause. The legal side: the record S1 has an entry of each kind, and the entries of BLANK
*> SCREEN, BELL and ERASE EOL hold that clause alone. The entries with PICTURE and FROM, with PICTURE and a numeric
*> literal, with an alphanumeric literal alone and with a boolean literal alone take columns 1 to 3, 4 and 5, 6 to 9,
*> and 10 of line 1, each with COLUMN PLUS 1 after the one before (§2002:13.16.14.3 GR15: "the screen item starts
*> immediately following the preceding screen item"), so the entry with PICTURE and TO starts in column 11.
*> The position of an input item is read from the cursor locator: the enter key ends the ACCEPT with no other key, so
*> the cursor is where the statement puts it, at the start of the first input item (§2002:14.8.1.3 GR18: the locator
*> holds zeros, no position of an input item), and §2002:14.8.1.3 GR23: "It shall be updated to give the line and
*> column position of the cursor when the ACCEPT terminates." The first three characters are the line and the last
*> three the column (§2002:9.2.5).
*> The first ACCEPT gives line 1 column 11: a compiler that drops one of the four output entries, or gives it another
*> size, gives another column. In the second ACCEPT the keys XY fill the item with TO, whose AUTO clause moves the
*> cursor on (§2002:13.16.3.2 GR4), Z goes to the item with USING, which holds spaces, and the enter key ends the
*> statement (§2002:14.8.1.3 GR22). A compiler that asks an entry for more than the rule does not translate the
*> program.
*> The entry of the boolean literal has no USAGE clause, so the rule of the VALUE clause on the literal of a
*> specified usage says nothing of it (§2002:13.16.61.2 SR13: "if usage display is specified"). The national literal
*> stands on a line of its own, because the columns a national character takes are the implementor's. What BLANK,
*> ERASE and BELL do to a terminal is not a thing a program reads.
*> The later texts have the same rule: §2014:13.17.2 SR7, §2023:13.17.3 SR7.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGEL7.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-SRC PIC X(3) VALUE "SRC".
01  WS-T PIC X(2) VALUE "??".
01  WS-U PIC X(2) VALUE SPACES.
01  WS-FIRST PIC 9(6) VALUE ZERO.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  BLANK SCREEN.
    05  BELL.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-SRC.
    05  COLUMN PLUS 1 PIC 9(2) VALUE 12.
    05  COLUMN PLUS 1 VALUE "ABCD".
    05  COLUMN PLUS 1 VALUE B"1".
    05  COLUMN PLUS 1 PIC X(2) TO WS-T AUTO.
    05  COLUMN PLUS 1 PIC X(2) USING WS-U.
    05  ERASE EOL.
    05  LINE 2 COLUMN 1 VALUE N"NA" USAGE NATIONAL.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-CUR TO WS-FIRST
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "THE ITEM WITH PICTURE AND TO STARTS AT=" WS-FIRST "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "PICTURE AND TO=" WS-T "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "PICTURE AND USING=" WS-U "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
