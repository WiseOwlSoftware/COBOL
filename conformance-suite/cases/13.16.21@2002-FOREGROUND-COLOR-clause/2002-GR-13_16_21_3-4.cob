*>--- conformance-case
*> id: 2002-GR-13_16_21_3-4
*> rules: [2002-GR-13.16.21.3-4, 2002-GR-13.16.4.3-4, 2014-GR-13.18.23.3-4, GR-13.18.23.4-4, 2014-GR-13.18.4.3-4,
*>    GR-13.18.4.4-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.21.3 GR4: "When a FOREGROUND-COLOR clause is not specified or the value is not in the range 0 to 7, the
*> foreground color is implementor-defined." §2002:13.16.4.3 GR4: "When a BACKGROUND-COLOR clause is not specified or
*> the value is not in the range 0 to 7, the background color is implementor-defined." Which color the item has is the
*> implementor's; that the DISPLAY is executed is not. The foreground color 8, the background color 99 and an item with
*> no color clause are each displayed, and no exception condition is enabled, so each DISPLAY is successful. A compiler
*> that ends the run unit, or executes the ON EXCEPTION phrase, for one of them fails.
*> The later texts have the same rule: §2014:13.18.23.3 GR4, §2023:13.18.23.4 GR4, §2014:13.18.4.3 GR4, §2023:13.18.4.4
*> GR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. COLOUT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  FG PIC 99 VALUE 8.
01  BG PIC 99 VALUE 0.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " "
        FOREGROUND-COLOR FG BACKGROUND-COLOR BG.
01  S2.
    05  LINE 1 COLUMN 1 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    MOVE 7 TO FG
    MOVE 99 TO BG
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "FOREGROUND 8 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BACKGROUND 99 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLOR CLAUSE " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
