*>--- conformance-case
*> id: scr-legal-value-numeric-literal-numeric-edited
*> rules: [SR-13.18.63.3-15]
*> accept: {from: 2023}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2023:13.18.63.3 SR15: "In the screen section, literal-1 shall be an alphanumeric literal if usage display is
*> specified or a national literal if usage national is specified." NOTE 4 of the rule: "Where a numeric literal is
*> used for a numeric-edited data item, after conversion it is treated as though it were an alphanumeric or national
*> literal according to the specified usage." §2023:13.18.63.3 SR6 lets the literal of a numeric-edited item be
*> numeric. The legal side: an item ZZ9.9 with VALUE 12.5, first without a USAGE clause and then with USAGE DISPLAY.
*> The item has the five character positions of its PICTURE, columns 1 to 5. A second output item in column 6 is
*> beside it, and one in column 5 is on it: §2023:14.9.11.4 GR13: "If two or more of these elementary screen items
*> overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The checking is on, so the DISPLAY
*> executes ON EXCEPTION. A compiler that refuses the literal does not translate the program, and one that shows the
*> four characters of the literal prints OK twice.
*> The texts of 2002 and 2014 ask for an alphanumeric literal of a numeric-edited item (§2002:13.16.61.2 SR4,
*> §2014:13.18.63.2 SR4), so the test is one of the 2023 text alone.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY006.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC ZZ9.9 VALUE 12.5.
    05  LINE 1 COLUMN 6 VALUE "*".
01  S2.
    05  LINE 1 COLUMN 1 PIC ZZ9.9 VALUE 12.5.
    05  LINE 1 COLUMN 5 VALUE "*".
01  S3.
    05  LINE 1 COLUMN 1 PIC ZZ9.9 USAGE DISPLAY VALUE 12.5.
    05  LINE 1 COLUMN 6 VALUE "*".
01  S4.
    05  LINE 1 COLUMN 1 PIC ZZ9.9 USAGE DISPLAY VALUE 12.5.
    05  LINE 1 COLUMN 5 VALUE "*".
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
    MOVE SPACES TO RESULT-LINE
    STRING "NO USAGE, NEXT IN COLUMN 6=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO USAGE, NEXT IN COLUMN 5=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USAGE DISPLAY, NEXT IN COLUMN 6=" R3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USAGE DISPLAY, NEXT IN COLUMN 5=" R4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
