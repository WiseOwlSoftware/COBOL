*>--- conformance-case
*> id: 2002-GR-13_16_14_3-16
*> rules: [2002-GR-13.16.14.3-16, 2014-GR-13.18.14.3-16, GR-13.18.14.4-16]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.14.3 GR16: "A setting of COLUMN 1 is assumed for screen descriptions that specify the LINE clause but
*> omit the COLUMN clause." The item of two characters has LINE 2 and no COLUMN clause after an item in column 5 of line
*> 1. A second item is put beside the first or on it. §2002:14.8.10.3 GR12: "If two or more of these elementary screen
*> items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The DISPLAY is then unsuccessful
*> (GR18) and executes its ON EXCEPTION phrase, so the result tells which positions the item takes. Columns 1 and 2 of
*> line 2 are taken, columns 3 and 6 are free. A compiler that puts the item after the preceding one prints NO COLUMN
*> AND 6 EXC.
*> The later texts have the same rule: §2014:13.18.14.3 GR16, §2023:13.18.14.4 GR16.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. COLONE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 5 VALUE " ".
    05  LINE 2 VALUE "  ".
    05  LINE 2 COLUMN 2 VALUE " ".
01  S2.
    05  LINE 1 COLUMN 5 VALUE " ".
    05  LINE 2 VALUE "  ".
    05  LINE 2 COLUMN 1 VALUE " ".
01  S3.
    05  LINE 1 COLUMN 5 VALUE " ".
    05  LINE 2 VALUE "  ".
    05  LINE 2 COLUMN 3 VALUE " ".
01  S4.
    05  LINE 1 COLUMN 5 VALUE " ".
    05  LINE 2 VALUE "  ".
    05  LINE 2 COLUMN 6 VALUE " ".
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
    DISPLAY S3
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    DISPLAY S4
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLUMN AND 2 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLUMN AND 1 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLUMN AND 3 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLUMN AND 6 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
