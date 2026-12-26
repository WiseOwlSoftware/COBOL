*>--- conformance-case
*> id: scr-show-value-implies-picture-x
*> rules: [2002-GR-13.15.3-3, 2014-SR-13.17.2-10, SR-13.17.3-10]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.15.3 GR3: "The PICTURE clause may be omitted when an alphanumeric, boolean, or national literal is
*> specified in the VALUE clause. A PICTURE clause is implied as follows: a) if the literal is alphanumeric, 'PICTURE
*> X(length)'". The entry of the literal "AB" writes no PICTURE clause, so the item has two character positions,
*> columns 1 and 2 of line 1.
*> A second output item is put in column 3 and then in column 2. §2002:14.8.10.3 GR12: "If two or more of these
*> elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The checking is
*> on, so the DISPLAY with the item in column 2 is unsuccessful and executes ON EXCEPTION, and the one with the item in
*> column 3 does not. A compiler that implies a PICTURE of one character, or of three, prints OK twice or EXC twice.
*> The same is shown for a literal of five characters with the second item in columns 6 and 5, so a length that is the
*> same for every literal fails too.
*> Case c) of the rule: "if the literal is national, 'PICTURE N(length)'". The entry of S5 writes USAGE NATIONAL, the
*> national literal N"AB" and no PICTURE clause. The columns a national character takes are the implementor's, so the
*> test shows of this entry that it is translated and that its DISPLAY, the one item of its record, sets no condition.
*> A compiler that asks for a PICTURE clause beside a national literal does not translate the program.
*> The later texts have the rule as a syntax rule and for a literal that is not of length zero: §2014:13.17.2 SR10,
*> §2023:13.17.3 SR10. Case b): "if the literal is boolean, 'PICTURE 1(length)'". The entry of the literal B"101" has
*> no USAGE clause, so the rule of the VALUE clause on the literal of a specified usage says nothing of it
*> (§2002:13.16.61.2 SR13). It has three positions, columns 1 to 3: the second item in column 4 is beside it and in
*> column 3 on it.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWVALPX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-F PIC X VALUE "*".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
    05  R6 PIC X(4) VALUE "NONE".
    05  R7 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  LINE 1 COLUMN 3 PIC X FROM WS-F.
01  S2.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  LINE 1 COLUMN 2 PIC X FROM WS-F.
01  S3.
    05  LINE 1 COLUMN 1 VALUE "ABCDE".
    05  LINE 1 COLUMN 6 PIC X FROM WS-F.
01  S4.
    05  LINE 1 COLUMN 1 VALUE "ABCDE".
    05  LINE 1 COLUMN 5 PIC X FROM WS-F.
01  S5.
    05  LINE 1 COLUMN 1 USAGE NATIONAL VALUE N"AB".
01  S6.
    05  LINE 1 COLUMN 1 VALUE B"101".
    05  LINE 1 COLUMN 4 PIC X FROM WS-F.
01  S7.
    05  LINE 1 COLUMN 1 VALUE B"101".
    05  LINE 1 COLUMN 3 PIC X FROM WS-F.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S3
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    DISPLAY S4
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    DISPLAY S5
        ON EXCEPTION MOVE "EXC" TO R5
        NOT ON EXCEPTION MOVE "OK" TO R5
    END-DISPLAY
    DISPLAY S6
        ON EXCEPTION MOVE "EXC" TO R6
        NOT ON EXCEPTION MOVE "OK" TO R6
    END-DISPLAY
    DISPLAY S7
        ON EXCEPTION MOVE "EXC" TO R7
        NOT ON EXCEPTION MOVE "OK" TO R7
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "TWO CHARACTERS, NEXT IN COLUMN 3 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TWO CHARACTERS, NEXT IN COLUMN 2 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIVE CHARACTERS, NEXT IN COLUMN 6 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIVE CHARACTERS, NEXT IN COLUMN 5 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL LITERAL, NO PICTURE " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THREE BOOLEAN POSITIONS, NEXT IN COLUMN 4 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THREE BOOLEAN POSITIONS, NEXT IN COLUMN 3 " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
