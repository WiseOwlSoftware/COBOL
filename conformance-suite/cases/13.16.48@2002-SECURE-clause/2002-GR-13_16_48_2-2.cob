*>--- conformance-case
*> id: 2002-GR-13_16_48_2-2
*> rules: [2002-GR-13.16.48.2-2, 2014-GR-13.18.50.2-2, GR-13.18.50.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.48.2 GR2: "The SECURE clause has an effect only during the execution of an ACCEPT statement referencing
*> the screen item." So a DISPLAY treats a SECURE item as any other. §2002:14.8.10.3 GR12: "If two or more of these
*> elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The DISPLAY is
*> then unsuccessful (GR18) and executes its ON EXCEPTION phrase. The SECURE item has the columns 1 to 3: a second item
*> in column 3 overlaps it, one in column 4 does not. A compiler that leaves the SECURE item out of a DISPLAY finds no
*> overlap and prints OVERLAPPED OK.
*> The later texts have the same rule: §2014:13.18.50.2 GR2, §2023:13.18.50.3 GR2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SECDSP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A SECURE.
    05  LINE 1 COLUMN 3 VALUE " ".
01  S2.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A SECURE.
    05  LINE 1 COLUMN 4 VALUE " ".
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
    MOVE SPACES TO RESULT-LINE
    STRING "SECURE FIELD, OVERLAPPED " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECURE FIELD, FREE " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
