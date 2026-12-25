*>--- conformance-case
*> id: scr-show-column-beyond-the-terminal
*> rules: [2002-GR-13.16.14.3-19, 2014-GR-13.18.14.3-19, GR-13.18.14.4-19, 2002-GR-13.16.14.3-13,
*>    2014-GR-13.18.14.3-13, GR-13.18.14.4-13]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-column-beyond-the-terminal.in
*> source-format: free
*>---
*> §2002:13.16.14.3 GR19: "If the explicit or implicit column number of the first character of the screen item
*> exceeds the number of columns available for a terminal, the EC-SCREEN-STARTING-COLUMN exception condition is set
*> to exist and that screen item does not take part in the execution of the ACCEPT screen or DISPLAY screen
*> statement. Otherwise, if the starting column and length of a screen item are such that the field would extend
*> beyond the end of the terminal line, the EC-SCREEN-ITEM-TRUNCATED exception condition is set to exist and the
*> field is truncated at the end of the line." A terminal has at most 999 columns, since the cursor locator gives the
*> column with three digits (§2002:9.2.5), so column 1000 is beyond the end of every one. The checking of the
*> EC-SCREEN conditions is on.
*> An implicit column number: G1 is a group of the record S1 after an item in column 999, and its item has COLUMN
*> PLUS 1, so column 1000; the item of G2 has no COLUMN and no LINE clause, for which COLUMN PLUS 1 is assumed
*> (§2002:13.16.14.3 GR17b). DISPLAY of each group alone sets EC-SCREEN-STARTING-COLUMN. G3 is a group like G1 after
*> an item in column 1, and sets nothing. The three show too that the DISPLAY of a portion puts it where the whole
*> record has it (§2002:13.16.14.3 GR13); a compiler that places a group as a record of its own prints OK three
*> times.
*> A field of 1000 characters in column 1 of an ACCEPT sets EC-SCREEN-ITEM-TRUNCATED, and what is left of it gets the
*> keys.
*> The item takes no part in the DISPLAY: the last two DISPLAY statements are executed with the checking of
*> EC-SCREEN-FIELD-OVERLAP alone. The two items of S5 are both in column 1000; neither takes part, so they do not
*> overlap (§2002:14.8.10.3 GR12). The two of S6 are both in column 1 and do. A compiler that keeps the items of S5
*> in the statement prints EXC for them.
*> The later texts have the same rules: §2014:13.18.14.3 GR19, §2023:13.18.14.4 GR19, §2014:13.18.14.3 GR13,
*> §2023:13.18.14.4 GR13.
*> The standard input holds the keys of the operator; a line end is the enter key.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY008.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-BIG PIC X(1000) VALUE ALL "?".
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  R4 PIC X(4) VALUE "NONE".
01  R5 PIC X(4) VALUE "NONE".
01  R6 PIC X(4) VALUE "NONE".
01  EC-1 PIC X(31) VALUE SPACES.
01  EC-2 PIC X(31) VALUE SPACES.
01  EC-4 PIC X(31) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 999 VALUE "A".
    05  G1.
        10  COLUMN PLUS 1 VALUE "B".
01  S2.
    05  LINE 1 COLUMN 999 VALUE "A".
    05  G2.
        10  VALUE "B".
01  S3.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  G3.
        10  COLUMN PLUS 1 VALUE "B".
01  S4.
    05  LINE 1 COLUMN 1 PIC X(1000) TO WS-BIG.
01  S5.
    05  LINE 1 COLUMN 1000 VALUE "A".
    05  LINE 1 COLUMN 1000 VALUE "B".
01  S6.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 1 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY G1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY G2
        ON EXCEPTION
            MOVE "EXC" TO R2
            MOVE FUNCTION EXCEPTION-STATUS TO EC-2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY G3
        ON EXCEPTION
            MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    ACCEPT S4
        ON EXCEPTION
            MOVE "EXC" TO R4
            MOVE FUNCTION EXCEPTION-STATUS TO EC-4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-ACCEPT
>>TURN EC-SCREEN CHECKING OFF
>>TURN EC-SCREEN-FIELD-OVERLAP CHECKING ON
    DISPLAY S5
        ON EXCEPTION
            MOVE "EXC" TO R5
        NOT ON EXCEPTION MOVE "OK" TO R5
    END-DISPLAY
    DISPLAY S6
        ON EXCEPTION
            MOVE "EXC" TO R6
        NOT ON EXCEPTION MOVE "OK" TO R6
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN PLUS 1 AFTER COLUMN 999=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CONDITION OF COLUMN PLUS 1=" EC-1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO CLAUSE AFTER COLUMN 999=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CONDITION OF NO CLAUSE=" EC-2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN PLUS 1 AFTER COLUMN 1=" R3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT OF 1000 CHARACTERS=" R4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CONDITION OF THE ACCEPT=" EC-4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED=" WS-BIG (1:4) "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TWO ITEMS IN COLUMN 1000=" R5 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TWO ITEMS IN COLUMN 1=" R6 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
