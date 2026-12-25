*>--- conformance-case
*> id: 2002-GR-14_8_10_3-13
*> rules: [2002-GR-14.8.10.3-13, 2002-GR-14.8.10-p2, 2014-GR-14.9.10.3-14, 2014-GR-14.9.10-p2, GR-14.9.11.4-14, GR-14.9.11.1-p2,
*>    FMT-14.9.11.2, 2014-FMT-14.9.10.1, 2002-FMT-14.8.10.1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:14.8.10.3 GR13: "The LINE and COLUMN phrases give the position on the terminal display screen at which the
*> screen record associated with screen-name-1 is to start." The record starts at line 1 and column 1, then at line
*> 99999, then at column 99999, each given by identifiers. No terminal has that line or column, so the last two are
*> unsuccessful (§2002:13.16.33.3 GR14 and 14.8.10.3 GR18). A compiler that ignores the LINE or the COLUMN phrase prints
*> OK for one of them. That the identifiers are evaluated once is not shown.
*> §2002:14.8.10 p2: the statement causes data "to be displayed on the terminal screen with specified attributes and at the
*> specified position." The failures of the last two show the position; the data and the attributes are seen on the
*> terminal only.
*> The later texts have the same rule: §2014:14.9.10.3 GR14, §2023:14.9.11.4 GR14.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. DSPATLIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-L PIC 9(5) VALUE 99999.
01  WS-ONE PIC 9 VALUE 1.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 AT LINE WS-ONE COLUMN WS-ONE
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S1 AT LINE WS-L COLUMN WS-ONE
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S1 AT LINE WS-ONE COLUMN WS-L
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 1 COLUMN 1 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 99999 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 99999 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
