*>--- conformance-case
*> id: 2002-GR-14_8_1_3-15
*> rules: [2002-GR-14.8.1.3-15, 2014-GR-14.9.1.3-15, GR-14.9.1.4-15,
*>    2002-FMT-14.8.1.1, 2014-FMT-14.9.1.1, FMT-14.9.1.2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:14.8.1.3 GR15: "The LINE and COLUMN phrases give the position on the terminal display screen at which the
*> screen record associated with screen-name-1 is to start." The record starts at line 99999, given by an identifier. No
*> terminal has that line, so the item on line 1 of the record is not on the screen. §2002:9.2.3 L2.3: "CRT status =
*> 8000. The ACCEPT screen statement was unsuccessful because no input screen item was located at a valid screen
*> position." The field keeps its value. A compiler that ignores the LINE phrase waits for the operator.
*> The later texts have the same rule: §2014:14.9.1.3 GR15, §2023:14.9.1.4 GR15.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCATLIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-IN PIC X(3) VALUE "KEP".
01  WS-L PIC 9(5) VALUE 99999.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-IN.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 AT LINE WS-L
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT BEYOND THE SCREEN " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT " WS-CRT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-IN DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
