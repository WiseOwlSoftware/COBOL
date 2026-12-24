*>--- conformance-case
*> id: 2002-GR-14_8_1_3-24
*> rules: [2002-GR-14.8.1.3-24, 2014-GR-14.9.1.3-24, GR-14.9.1.4-24]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-14_8_1_3-24.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR24: "If the execution of the ACCEPT statement results in a successful completion with normal
*> termination, the ON EXCEPTION phrase, if specified, is ignored and control is transferred to the end of the ACCEPT
*> statement or, if the NOT ON EXCEPTION phrase is specified, to imperative-statement-2." The operator ends three
*> ACCEPT statements by the enter key: one with both phrases, one with ON EXCEPTION alone and one whose NOT ON
*> EXCEPTION phrase transfers control by GO TO. A compiler that executes the ON EXCEPTION phrase, passes over the
*> other one or comes back from the GO TO shows it. The standard input holds the keys of the operator; a line end is
*> the enter key.
*> The later texts have the same rule: §2014:14.9.1.3 GR24, §2023:14.9.1.4 GR24.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCPHR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R2
    END-ACCEPT
    ACCEPT S1
        NOT ON EXCEPTION GO TO AFTER-IT
    END-ACCEPT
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
    MOVE SPACES TO RESULT-LINE
    STRING "LAST FIELD=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
