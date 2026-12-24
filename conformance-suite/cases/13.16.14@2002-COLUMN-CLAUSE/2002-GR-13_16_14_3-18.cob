*>--- conformance-case
*> id: 2002-GR-13_16_14_3-18
*> rules: [2002-GR-13.16.14.3-18, 2014-GR-13.18.14.3-18, GR-13.18.14.4-18]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.14.3 GR18: "If a column number of zero is specified, the EC-SCREEN-STARTING-COLUMN exception condition is
*> set to exist and the results are as if 1 were specified for the column number." The column number is an identifier
*> with the value 0. The checking of the exception is on, so the DISPLAY is unsuccessful and FUNCTION EXCEPTION-STATUS
*> returns the name of the condition; with 1 the same DISPLAY is successful. A compiler that takes 0 as 1 with no
*> exception condition, or sets another one, fails. That the item then stands in column 1 is seen on the terminal only.
*> The later texts have the same rule: §2014:13.18.14.3 GR18, §2023:13.18.14.4 GR18.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. COLZERO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-COL PIC 9 VALUE 0.
01  EC-NAME PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN WS-COL VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    MOVE 1 TO WS-COL
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 0 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 1 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-NAME
    STOP RUN.
