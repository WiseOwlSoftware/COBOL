*>--- conformance-case
*> id: 2002-GR-14_8_10_3-14
*> rules: [2002-GR-14.8.10.3-14, 2002-GR-14.8.10.3-15, 2014-GR-14.9.10.3-15, GR-14.9.11.4-15, 2014-GR-14.9.10.3-16,
*>     GR-14.9.11.4-16, FMT-14.9.11.2, 2014-FMT-14.9.10.1, DOC-A.4.2-9, 2014-DOC-A.4.1-9, 2002-DOC-B.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:14.8.10.3 GR14: "If the LINE phrase is not specified, the screen record starts on line 1." §2002:14.8.10.3
*> GR15: "If the COLUMN phrase is not specified, the screen record starts in column 1." After a DISPLAY at line 99999
*> and column 99999, which no terminal has, a DISPLAY without LINE, one without COLUMN and one without either are
*> successful, because line 1 and column 1 are on every terminal. A compiler that takes over the position of the last
*> DISPLAY for an omitted phrase prints EXC. Another default that is on the screen is seen on the terminal only.
*> The later texts have the same rule: §2014:14.9.10.3 GR15, §2023:14.9.11.4 GR15, §2014:14.9.10.3 GR16, §2023:14.9.11.4
*> GR16.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. DSPNOPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-L PIC 9(5) VALUE 99999.
01  WS-ONE PIC 9 VALUE 1.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 AT LINE WS-L COLUMN WS-L
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S1 AT COLUMN WS-ONE
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S1 AT LINE WS-ONE
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "FAR AWAY " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO LINE " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLUMN " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEITHER " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
