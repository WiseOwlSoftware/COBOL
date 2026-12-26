*>--- conformance-case
*> id: scr-legal-plus-and-minus-after-the-first-item
*> rules: [2002-SR-13.16.14.2-13, 2014-SR-13.18.14.2-13, SR-13.18.14.3-13, 2002-SR-13.16.33.2-13,
*>    2014-SR-13.18.35.2-13, SR-13.18.35.3-13, 2002-GR-13.16.33.3-12, 2014-GR-13.18.35.3-12, GR-13.18.35.4-12,
*>    2002-GR-13.16.14.3-15, 2014-GR-13.18.14.3-15, GR-13.18.14.4-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-plus-and-minus-after-the-first-item.in
*> source-format: free
*>---
*> §2002:13.16.14.2 SR13 and §2002:13.16.33.2 SR13, of the COLUMN and the LINE clause: "Neither the PLUS phrase nor
*> the MINUS phrase shall be specified for the first elementary item in a screen record." The legal side: the first
*> elementary item of each record has no PLUS and no MINUS, and the phrases stand in the items after it: PLUS in both
*> clauses of a second item (S1), MINUS in both clauses of a second item (S2), PLUS and then MINUS in a second and a
*> third item (S3), COLUMN PLUS alone after a first item with neither clause (S4), and LINE PLUS alone (S5).
*> The position of an input item is read from the cursor locator: the enter key ends each ACCEPT with no other key,
*> so the cursor is where the statement puts it, at the start of the first input item (§2002:14.8.1.3 GR18: the
*> locator holds zeros, no position of an input item), and §2002:14.8.1.3 GR23: "It shall be updated to give the line
*> and column position of the cursor when the ACCEPT terminates." The first three characters are the line and the
*> last three the column (§2002:9.2.5).
*> The positions are those of §2002:13.16.14.3 GR15, "the column number is relative to the end of the preceding
*> screen item in the same screen record, such that if COLUMN PLUS 1 is specified, the screen item starts immediately
*> following the preceding screen item", and §2002:13.16.33.3 GR12, "the line number is relative to the end of the
*> preceding screen item in the same screen record". S1: the literal AB ends in line 2 column 4, so the item is in
*> line 3 column 6. S2: AB ends in line 5 column 11, so the item is in line 3 column 8. S3: ABCD ends in line 4
*> column 4, EF is in line 6 columns 7 and 8, so the item is in line 5 column 3. S4: AB is in line 1 columns 1 and 2
*> (§2002:13.16.14.3 GR17), so the item is in line 1 column 3. S5: the item is in line 5, and in column 1 because its
*> entry has a LINE clause and no COLUMN clause (§2002:13.16.14.3 GR16). A compiler that refuses PLUS or MINUS in a
*> later item does not translate the program, and one that takes the number as absolute gives another position.
*> The later texts have the same rule: §2014:13.18.14.2 SR13, §2014:13.18.35.2 SR13, §2023:13.18.14.3 SR13,
*> §2023:13.18.35.3 SR13.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGPLM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-T PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 VALUE "AB".
    05  LINE PLUS 1 COLUMN PLUS 2 PIC X TO WS-T.
01  S2.
    05  LINE 5 COLUMN 10 VALUE "AB".
    05  LINE MINUS 2 COLUMN MINUS 3 PIC X TO WS-T.
01  S3.
    05  LINE 4 COLUMN 1 VALUE "ABCD".
    05  LINE PLUS 2 COLUMN PLUS 3 VALUE "EF".
    05  LINE MINUS 1 COLUMN MINUS 5 PIC X TO WS-T.
01  S4.
    05  VALUE "AB".
    05  COLUMN PLUS 1 PIC X TO WS-T.
01  S5.
    05  LINE 2 COLUMN 4 VALUE "AB".
    05  LINE PLUS 3 PIC X TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "PLUS IN THE SECOND ITEM=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "MINUS IN THE SECOND ITEM=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S3 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "PLUS, THEN MINUS IN THE THIRD ITEM=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S4 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN PLUS ALONE=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S5 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LINE PLUS ALONE=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
