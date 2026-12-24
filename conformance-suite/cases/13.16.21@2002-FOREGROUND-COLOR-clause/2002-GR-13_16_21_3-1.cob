*>--- conformance-case
*> id: 2002-GR-13_16_21_3-1
*> rules: [2002-GR-13.16.21.3-1, 2002-GR-13.16.4.3-1, 2014-GR-13.18.23.3-1, GR-13.18.23.4-1, 2014-GR-13.18.4.3-1,
*>    GR-13.18.4.4-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.21.3 GR1: "the content of the data item referenced by identifier-1 shall be in the range of 0 to 7" The
*> rule for the background color, §2002:13.16.4.3 GR1, is the same. Each value from 0 to 7 is the foreground color of
*> one DISPLAY and the background color of another, and all eight DISPLAY statements are successful. A compiler that
*> refuses a value of the range at run time counts fewer than 8.
*> The later texts have the same rule: §2014:13.18.23.3 GR1, §2023:13.18.23.4 GR1, §2014:13.18.4.3 GR1, §2023:13.18.4.4
*> GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. COLIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  FG PIC 99 VALUE 0.
01  BG PIC 99 VALUE 0.
01  IN-RANGE PIC 99 VALUE 0.
01  E PIC Z9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " "
        FOREGROUND-COLOR FG BACKGROUND-COLOR BG.
PROCEDURE DIVISION.
MAIN-PARA.
    PERFORM VARYING FG FROM 0 BY 1 UNTIL FG > 7
        COMPUTE BG = 7 - FG
        DISPLAY S1
            NOT ON EXCEPTION ADD 1 TO IN-RANGE
        END-DISPLAY
    END-PERFORM
    MOVE IN-RANGE TO E
    MOVE SPACES TO RESULT-LINE
    STRING "COLORS 0 TO 7 " E DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
