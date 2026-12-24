*>--- conformance-case
*> id: 2002-GR-14_8_10_3-16
*> rules: [2002-GR-14.8.10.3-16, 2014-GR-14.9.10.3-17, GR-14.9.11.4-17]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.10.3 GR16: "If the execution of the DISPLAY statement is successful, the ON EXCEPTION phrase, if
*> specified, is ignored and control is transferred to the end of the DISPLAY statement or, if the NOT ON EXCEPTION
*> phrase is specified, to imperative-statement-2." Three DISPLAY statements of one valid item are successful: one
*> with both phrases, one with ON EXCEPTION alone and one whose NOT ON EXCEPTION phrase transfers control by GO TO. A
*> compiler that executes the ON EXCEPTION phrase, passes over the other one or comes back from the GO TO shows it.
*> The later texts have the same rule: §2014:14.9.10.3 GR17, §2023:14.9.11.4 GR17.
IDENTIFICATION DIVISION.
PROGRAM-ID. DSPPHR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "ITEM".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R2
    END-DISPLAY
    DISPLAY S1
        NOT ON EXCEPTION GO TO AFTER-IT
    END-DISPLAY
    MOVE "BACK" TO R3.
AFTER-IT.
    MOVE SPACES TO RESULT-LINE
    STRING "BOTH PHRASES " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ON EXCEPTION ALONE " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "GO TO IN THE PHRASE " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
