*>--- conformance-case
*> id: scr-show-item-truncated-by-its-column
*> rules: [2002-GR-13.16.14.3-19, 2014-GR-13.18.14.3-19, GR-13.18.14.4-19]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.14.3 GR19: "Otherwise, if the starting column and length of a screen item are such that the field would
*> extend beyond the end of the terminal line, the EC-SCREEN-ITEM-TRUNCATED exception condition is set to exist and the
*> field is truncated at the end of the line." §2014:13.18.14.3 GR19 and §2023:13.18.14.4 GR19 have the same rule. The
*> checking of the EC-SCREEN conditions is on.
*> The program finds the last column of the terminal: an item of one character is displayed in column 1, 2, 3 and so
*> on until the DISPLAY is unsuccessful, which is the column behind the last one (the first sentence of GR19). Then an
*> item of two characters is displayed in the last column and in the column before it. The first has one character
*> beyond the line: the ON EXCEPTION phrase is executed and FUNCTION EXCEPTION-STATUS gives the name of the condition.
*> The second ends in the last column, so its DISPLAY is successful. The terminal has 2 columns or more.
*> Fails if the length alone is compared with the number of columns (OK for both), if a field that ends in the last
*> column is taken for one beyond it, or if the condition is that of an item that starts beyond the line.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. P7B3SCR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC 9(5) VALUE 0.
01  WS-END PIC X VALUE "N".
01  EC-1 PIC X(31) VALUE SPACES.
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN WS-C VALUE "A".
01  S2.
    05  LINE 1 COLUMN WS-C VALUE "BC".
PROCEDURE DIVISION.
MAIN-PARA.
    PERFORM UNTIL WS-END = "Y" OR WS-C = 9999
        ADD 1 TO WS-C
        DISPLAY S1
            ON EXCEPTION MOVE "Y" TO WS-END
        END-DISPLAY
    END-PERFORM
    SUBTRACT 1 FROM WS-C
    DISPLAY S2
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    SUBTRACT 1 FROM WS-C
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "TWO CHARACTERS FROM THE LAST COLUMN " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "TWO CHARACTERS FROM THE COLUMN BEFORE IT " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
