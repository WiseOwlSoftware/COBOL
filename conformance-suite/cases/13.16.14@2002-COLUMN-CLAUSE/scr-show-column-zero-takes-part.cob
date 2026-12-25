*>--- conformance-case
*> id: scr-show-column-zero-takes-part
*> rules: [2002-GR-13.16.14.3-18, 2014-GR-13.18.14.3-18, GR-13.18.14.4-18, 2002-GR-14.5.12.1.5-T14.97,
*>    2014-GR-14.6.12.1.5-T14.108, GR-14.6.13.1.6-T13.133]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-column-zero-takes-part.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.14.3 GR18: "If a column number of zero is specified, the EC-SCREEN-STARTING-COLUMN exception condition
*> is set to exist and the results are as if 1 were specified for the column number." The column number of the one
*> input item is an identifier with the value 0, and the checking of the exception is on.
*> The item takes part in the ACCEPT as if it stood in column 1: the keys ABC go to it, the enter key ends the ACCEPT
*> and WS-A holds ABC. The condition exists, so the ON EXCEPTION phrase is executed (§2002:14.8.1.3 GR25: "or causes an
*> EC-SCREEN exception condition to exist") and FUNCTION EXCEPTION-STATUS gives its name. A compiler that leaves an
*> item in column 0 out, as it does one on line 0, has no input item and leaves KEP in WS-A; one that takes 0 as 1 with
*> no condition executes NOT ON EXCEPTION.
*> §2002:14.5.12.1.5 Table 14 row 97: "EC-SCREEN-STARTING-COLUMN | NF | Screen item starting column exceeds line size".
*> The condition is not fatal: the DISPLAY of the second record, with no ON EXCEPTION phrase in a program with no
*> declarative, is followed by the next statement, and the last result line is written.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule and row: §2014:13.18.14.3 GR18, §2023:13.18.14.4 GR18, §2014:14.6.12.1.5 Table 14
*> row 108, §2023:14.6.13.1.6 Table 13 row 133.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWCOL0.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  EC-1 PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN WS-Z PIC X(3) TO WS-A.
01  S2.
    05  LINE 1 COLUMN WS-Z VALUE "X".
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    DISPLAY S2 END-DISPLAY
    MOVE "ON" TO R2
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT COLUMN 0 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM IN COLUMN 0=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER THE DISPLAY " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
