*>--- conformance-case
*> id: scr-show-value-of-a-displayable-item
*> rules: [2002-GR-13.16.61-p1, 2014-GR-13.18.63-p1, GR-13.18.63.1-p1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.61 p1: "The VALUE clause specifies the initial value of communication section, local-storage section,
*> and working-storage section data items, the values used by explicit and implicit INITIALIZE statements, the values
*> associated with condition-names, the value of report section printable items and screen section displayable items,
*> and the values used by the VALIDATE statement." This test shows the screen section.
*> The screen items have no PICTURE clause, so all that is displayed of them is the value: HELLO takes the columns 1 to
*> 5 of line 1, and HI the columns 1 and 2. A second item is put on the last of those columns or behind it.
*> §2002:14.8.10.3 GR12: "If two or more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP
*> exception condition is set to exist." The DISPLAY then executes its ON EXCEPTION phrase (GR18), so the result tells
*> which position the item takes. The end of each item is where the characters of its own literal end. The characters
*> themselves are seen on the terminal only.
*> A compiler that ignores the clause has nothing to display and prints OK four times, and one that gives every such
*> item one size prints another line for HI or for HELLO.
*> The later texts have the same rule: §2014:13.18.63 p1, §2023:13.18.63.1 p1.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPVALUE.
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
    05  LINE 1 COLUMN 1 VALUE "HELLO".
    05  LINE 1 COLUMN 5 VALUE "X".
01  S2.
    05  LINE 1 COLUMN 1 VALUE "HELLO".
    05  LINE 1 COLUMN 6 VALUE "X".
01  S3.
    05  LINE 1 COLUMN 1 VALUE "HI".
    05  LINE 1 COLUMN 2 VALUE "X".
01  S4.
    05  LINE 1 COLUMN 1 VALUE "HI".
    05  LINE 1 COLUMN 3 VALUE "X".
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
    STRING "HELLO AND COLUMN 5 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "HELLO AND COLUMN 6 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "HI AND COLUMN 2 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "HI AND COLUMN 3 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
