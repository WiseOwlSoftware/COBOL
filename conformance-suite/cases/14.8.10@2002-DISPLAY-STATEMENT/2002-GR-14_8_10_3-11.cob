*>--- conformance-case
*> id: 2002-GR-14_8_10_3-11
*> rules: [2002-GR-14.8.10.3-11, 2014-GR-14.9.10.3-12, GR-14.9.11.4-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.10.3 GR11: "Column and line number positions are specified in terms of alphanumeric character positions."
*> The unit decides whether two items overlap. §2002:14.8.10.3 GR12: "If two or more of these elementary screen items
*> overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The DISPLAY is then unsuccessful (GR18)
*> and executes its ON EXCEPTION phrase. Four characters from column 1 have the columns 1 to 4, so an item in column 4
*> overlaps them and one in column 5 does not. A compiler that counts a column in a smaller unit prints COLUMN 5 EXC,
*> one that counts in a larger unit prints COLUMN 4 OK.
*> The later texts have the same rule: §2014:14.9.10.3 GR12, §2023:14.9.11.4 GR12.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. COLUNIT.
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
    05  LINE 1 COLUMN 1 VALUE "AAAA".
    05  LINE 1 COLUMN 4 VALUE "B".
01  S2.
    05  LINE 1 COLUMN 1 VALUE "AAAA".
    05  LINE 1 COLUMN 5 VALUE "B".
    05  LINE 2 COLUMN 1 VALUE "C".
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
    STRING "COLUMN 4 AFTER FOUR CHARACTERS " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 5 AFTER FOUR CHARACTERS " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
