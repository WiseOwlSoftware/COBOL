*>--- conformance-case
*> id: scr-show-item-longer-than-the-line
*> rules: [2002-GR-13.16.14.3-19, 2014-GR-13.18.14.3-19, GR-13.18.14.4-19, 2002-GR-14.5.12.1.5-T14.95,
*>    2014-GR-14.6.12.1.5-T14.106, GR-14.6.13.1.6-T13.131]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-item-longer-than-the-line.in
*> source-format: free
*>---
*> §2002:13.16.14.3 GR19: "If the explicit or implicit column number of the first character of the screen item exceeds
*> the number of columns available for a terminal, the EC-SCREEN-STARTING-COLUMN exception condition is set to exist and
*> that screen item does not take part in the execution of the ACCEPT screen or DISPLAY screen statement. Otherwise, if
*> the starting column and length of a screen item are such that the field would extend beyond the end of the terminal
*> line, the EC-SCREEN-ITEM-TRUNCATED exception condition is set to exist and the field is truncated at the end of the
*> line." The checking of the exceptions is on.
*> The second sentence: an item of 999 characters in column 1, a line no terminal has. The DISPLAY is unsuccessful
*> (§2002:14.8.10.3 GR18: "upon completion, the execution of the DISPLAY statement is considered unsuccessful"), the ON
*> EXCEPTION phrase is executed and FUNCTION EXCEPTION-STATUS gives the name of the condition. An item of 3 characters
*> in column 1 ends inside every line, so its DISPLAY is successful: a compiler that raises the condition for every
*> item fails there.
*> The first sentence: column 999, which no terminal has. The DISPLAY of an item there is unsuccessful with the other
*> condition. The ACCEPT names a record with an input item in column 999 and one in column 1 of the next line: the
*> first does not take part, so WS-A keeps KEP, and the second takes the keys ABC, which go to positions that hold
*> spaces; the condition exists, so the ON EXCEPTION phrase is executed (§2002:14.8.1.3 GR25: "or causes an EC-SCREEN
*> exception condition to exist"). A compiler that places the item in the last column, or leaves the whole record
*> out, gives WS-A the keys or leaves WS-B as it was; one that takes column 999 for a truncated item gives the other
*> name.
*> §2002:14.5.12.1.5 Table 14 row 95: "EC-SCREEN-ITEM-TRUNCATED | NF | Screen field too long for line". The condition
*> is not fatal: the last DISPLAY of the long item has no ON EXCEPTION phrase, the program has no declarative, and the
*> statement after it is executed, so the last result line is written.
*> Where the field is truncated on the terminal is not compared.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule and row, with "extend outside the end of the terminal line": §2014:13.18.14.3
*> GR19, §2023:13.18.14.4 GR19, §2014:14.6.12.1.5 Table 14 row 106, §2023:14.6.13.1.6 Table 13 row 131.
*> Fails if no condition is raised for a field longer than the line, if the condition of a field that starts beyond the
*> line is given to it or the other way round, if an item that starts beyond the line takes part in the ACCEPT, or if
*> the run ends at the condition.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWTR999.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-L PIC X(999) VALUE ALL "L".
01  WS-A PIC X(3) VALUE "KEP".
01  WS-B PIC X(3) VALUE "???".
01  WS-C PIC X(3) VALUE "OUT".
01  EC-1 PIC X(31) VALUE SPACES.
01  EC-2 PIC X(31) VALUE SPACES.
01  EC-3 PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(999) FROM WS-L.
01  S2.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-C.
01  S3.
    05  LINE 1 COLUMN 999 PIC X(3) FROM WS-C.
01  S4.
    05  LINE 1 COLUMN 999 PIC X(3) TO WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S3
        ON EXCEPTION
            MOVE "EXC" TO R3
            MOVE FUNCTION EXCEPTION-STATUS TO EC-2
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    ACCEPT S4
        ON EXCEPTION
            MOVE "EXC" TO R4
            MOVE FUNCTION EXCEPTION-STATUS TO EC-3
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-ACCEPT
    DISPLAY S1 END-DISPLAY
    MOVE "ON" TO R5
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY 999 CHARACTERS " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY 3 CHARACTERS " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY COLUMN 999 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-2
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT COLUMN 999 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-3
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM IN COLUMN 999=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM IN COLUMN 1=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER THE LAST STATEMENT " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
