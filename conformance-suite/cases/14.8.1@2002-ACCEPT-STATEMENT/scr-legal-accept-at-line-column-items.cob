*>--- conformance-case
*> id: scr-legal-accept-at-line-column-items
*> rules: [2002-SR-14.8.1.2-5, 2014-SR-14.9.1.2-5, SR-14.9.1.3-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-accept-at-line-column-items.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.2 SR5: "Identifier-3 and identifier-4 shall be unsigned integer data items." The legal side: unsigned
*> integer items in the LINE phrase and in the COLUMN phrase of four ACCEPT statements: an item of three digits with
*> one of two, an item of four digits with one of one, an item in the LINE phrase alone and an item in the COLUMN
*> phrase alone.
*> The phrases give the start of the record (§2002:14.8.1.3 GR15: "The LINE and COLUMN phrases give the position on
*> the terminal display screen at which the screen record associated with screen-name-1 is to start."), and the input
*> item of the record is in its line 2 and its column 3, so a record that starts in line L and column C has the item
*> in line L + 1 and column C + 2. Without the LINE phrase the record starts on line 1 and without the COLUMN phrase
*> in column 1 (§2002:14.8.1.3 GR16, GR17).
*> The position of an input item is read from the cursor locator: the enter key ends the ACCEPT with no other key, so
*> the cursor is where the statement puts it, at the start of the first input item (§2002:14.8.1.3 GR18: the locator
*> holds zeros, no position of an input item), and §2002:14.8.1.3 GR23: "It shall be updated to give the line and
*> column position of the cursor when the ACCEPT terminates." The first three characters are the line and the last
*> three the column (§2002:9.2.5).
*> The four statements give line 4 column 6 for line 3 and column 4, line 6 column 9 for line 5 and column 7, line 3
*> column 3 for line 2 alone and line 2 column 7 for column 5 alone. A compiler that refuses an item in a phrase does
*> not translate the program, and one that does not read it gives another position.
*> The later texts have the same rule: §2014:14.9.1.2 SR5, §2023:14.9.1.3 SR5.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGAAT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-L1 PIC 9(3) VALUE 3.
01  WS-C1 PIC 9(2) VALUE 4.
01  WS-L2 PIC 9(4) VALUE 5.
01  WS-C2 PIC 9 VALUE 7.
01  WS-L3 PIC 9 VALUE 2.
01  WS-C4 PIC 9(2) VALUE 5.
01  WS-T PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 PIC X TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 AT LINE WS-L1 COLUMN WS-C1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LINE OF 3 DIGITS, COLUMN OF 2=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1 AT LINE WS-L2 COLUMN WS-C2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LINE OF 4 DIGITS, COLUMN OF 1=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1 AT LINE WS-L3 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LINE ALONE=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1 AT COLUMN WS-C4 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN ALONE=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
