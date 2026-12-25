*>--- conformance-case
*> id: scr-show-implied-picture-length
*> rules: [2002-GR-13.15.3-3, 2014-SR-13.17.2-10, SR-13.17.3-10]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-implied-picture-length.in
*> source-format: free
*>---
*> §2002:13.15.3 GR3: "The PICTURE clause may be omitted when an alphanumeric, boolean, or national literal is
*> specified in the VALUE clause. A PICTURE clause is implied as follows: a) if the literal is alphanumeric, 'PICTURE
*> X(length)' b) if the literal is boolean, 'PICTURE 1(length)' c) if the literal is national, 'PICTURE N(length)'
*> where length is the length of the literal as specified in 8.3.1.2, Literals." The columns an item takes are read
*> from the position of an input item with COLUMN PLUS 1 after it: the cursor locator holds zeros, the enter key ends
*> the ACCEPT with no other key, and the locator gets that position (§2002:14.8.1.3 GR18, GR23).
*> Case c): the columns a national character takes are the implementor's, so the position after the literal N"AB"
*> without a PICTURE clause is compared with the position after an item PIC N(2), which is the same, and after an
*> item PIC N(3), which is another.
*> The length is that of the value of the literal. "A""B" is written with six characters and has three, A, a
*> quotation symbol and B, so the next item starts in column 4. X"5C5C" has two characters of two hexadecimal digits
*> each, so the next item starts in column 3. A compiler that counts the characters written puts the next item
*> farther to the right.
*> The later texts have the rule as a syntax rule, for a literal that is not of length zero: §2014:13.17.2 SR10,
*> §2023:13.17.3 SR10.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY012.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  P1 PIC 9(6) VALUE ZERO.
01  P2 PIC 9(6) VALUE ZERO.
01  P3 PIC 9(6) VALUE ZERO.
01  P4 PIC 9(6) VALUE ZERO.
01  P5 PIC 9(6) VALUE ZERO.
01  WS-A PIC X VALUE SPACE.
01  WS-N PIC N(3) VALUE N"ABC".
01  R1 PIC X(5) VALUE "NONE".
01  R2 PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE N"AB".
    05  COLUMN PLUS 1 PIC X USING WS-A.
01  S2.
    05  LINE 1 COLUMN 1 PIC N(2) FROM WS-N.
    05  COLUMN PLUS 1 PIC X USING WS-A.
01  S3.
    05  LINE 1 COLUMN 1 PIC N(3) FROM WS-N.
    05  COLUMN PLUS 1 PIC X USING WS-A.
01  S4.
    05  LINE 1 COLUMN 1 VALUE "A""B".
    05  COLUMN PLUS 1 PIC X USING WS-A.
01  S5.
    05  LINE 1 COLUMN 1 VALUE X"5C5C".
    05  COLUMN PLUS 1 PIC X USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE ZERO TO WS-CUR
    ACCEPT S1 END-ACCEPT
    MOVE WS-CUR TO P1
    MOVE ZERO TO WS-CUR
    ACCEPT S2 END-ACCEPT
    MOVE WS-CUR TO P2
    MOVE ZERO TO WS-CUR
    ACCEPT S3 END-ACCEPT
    MOVE WS-CUR TO P3
    MOVE ZERO TO WS-CUR
    ACCEPT S4 END-ACCEPT
    MOVE WS-CUR TO P4
    MOVE ZERO TO WS-CUR
    ACCEPT S5 END-ACCEPT
    MOVE WS-CUR TO P5
    IF P1 = P2
        MOVE "SAME" TO R1
    ELSE
        MOVE "OTHER" TO R1
    END-IF
    IF P1 = P3
        MOVE "SAME" TO R2
    ELSE
        MOVE "OTHER" TO R2
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL LITERAL OF TWO AND PIC N(2)=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL LITERAL OF TWO AND PIC N(3)=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT AFTER A DOUBLED QUOTATION SYMBOL=" P4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT AFTER A HEXADECIMAL LITERAL=" P5 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
