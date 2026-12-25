*>--- conformance-case
*> id: scr-legal-entry-name-then-clauses-in-any-order
*> rules: [2002-SR-13.15.2-1, 2014-SR-13.17.2-1, SR-13.17.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-entry-name-then-clauses-in-any-order.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR1: "The entry-name clause, if specified, shall immediately follow level-number. If the entry-name
*> clause is specified, only the screen-name format or filler format may be specified. If the entry-name clause is
*> not specified, it is as if the FILLER format of the entry-name clause were specified. The remaining clauses may be
*> specified in any order." The legal side: three input items have the same five clauses, LINE, COLUMN, PICTURE,
*> USING and AUTO. The first has a screen-name after its level-number and the clauses in the order of the general
*> format; the second has FILLER and the clauses in the reverse order; the third has no entry-name and the clauses in
*> a third order.
*> Each clause acts wherever it stands. The items hold spaces: the keys AB fill the first, whose AUTO clause moves
*> the cursor on (§2002:13.16.3.2 GR4), CD the second and E goes to the third before the enter key, so PICTURE, USING
*> and AUTO act in each order.
*> The position of an input item is read from the cursor locator: the enter key ends the ACCEPT with no other key, so
*> the cursor is where the statement puts it, at the start of the first input item (§2002:14.8.1.3 GR18: the locator
*> holds zeros, no position of an input item), and §2002:14.8.1.3 GR23: "It shall be updated to give the line and
*> column position of the cursor when the ACCEPT terminates." The first three characters are the line and the last
*> three the column (§2002:9.2.5).
*> Three more ACCEPT statements name the first item and the groups that hold the second and the third, and give line
*> 2 column 3, line 4 column 5 and line 6 column 7, so LINE and COLUMN act in each order. A compiler that asks for
*> the order of the format does not translate the program, and one that drops a clause out of that order gives
*> another key or position.
*> The later texts have the same rule: §2014:13.17.2 SR1, §2023:13.17.3 SR1.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGENO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-A PIC X(2) VALUE SPACES.
01  WS-B PIC X(2) VALUE SPACES.
01  WS-C PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  S1-NAMED LINE 2 COLUMN 3 PIC X(2) USING WS-A AUTO.
    05  G-FILLER.
        10  FILLER AUTO USING WS-B PIC X(2) COLUMN 5 LINE 4.
    05  G-NONE.
        10  PIC X(2) AUTO COLUMN 7 USING WS-C LINE 6.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "SCREEN-NAME, THE ORDER OF THE FORMAT=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FILLER, THE REVERSE ORDER=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO ENTRY-NAME, A THIRD ORDER=" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1-NAMED END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "SCREEN-NAME AT=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT G-FILLER END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FILLER AT=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT G-NONE END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "NO ENTRY-NAME AT=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
