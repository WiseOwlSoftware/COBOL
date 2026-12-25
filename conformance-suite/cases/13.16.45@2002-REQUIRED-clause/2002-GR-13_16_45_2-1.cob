*>--- conformance-case
*> id: 2002-GR-13_16_45_2-1
*> rules: [2002-GR-13.16.45.2-1, 2002-GR-13.16.45.2-2, 2014-GR-13.18.47.2-1, GR-13.18.47.3-1, 2014-GR-13.18.47.2-2,
*>    GR-13.18.47.3-2, 2014-FMT-13.2.1, DOC-A.4.2-18, 2014-DOC-A.4.1-18]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: 2002-GR-13_16_45_2-1.in
*> source-format: free
*>---
*> §2002:13.16.45.2 GR1: "The REQUIRED clause has an effect only during the execution of an ACCEPT statement
*> referencing the screen item." An item satisfies the clause when it "contains at least one non-space character"
*> (§2002:13.16.45.2 GR3).
*> No effect in a DISPLAY: the item of S1 is empty and has the clause, and its DISPLAY is successful. No effect in an
*> ACCEPT of other items: S2 has an input item F1 and, after it, an empty input item F2 with the clause. ACCEPT F1 gets
*> X and the enter key, which ends it, and F2 is still empty. §2002:13.16.45.2 GR2: "The REQUIRED clause has no effect
*> until the cursor enters a screen item subject to the REQUIRED clause." ACCEPT S2 references both items; W and the
*> enter key are pressed in F1, before the cursor enters the empty F2, and the enter key ends the ACCEPT. The effect:
*> ACCEPT F2 rejects the enter key in the empty item, and Y and the enter key end it.
*> A compiler that lets the clause act in the DISPLAY takes the ON EXCEPTION phrase or waits; one that applies it to
*> the whole record in ACCEPT F1 or ACCEPT S2 rejects the enter key there and gives F1 other keys; one that never
*> applies it leaves F2 empty. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:13.18.47.2 GR1 and GR2, §2023:13.18.47.3 GR1 and GR2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. REQACC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-OTHER PIC X(3) VALUE "???".
01  WS-IN PIC X(3) VALUE SPACES.
01  IN-1 PIC X(3) VALUE "???".
01  OTHER-1 PIC X(3) VALUE "???".
01  R3 PIC X(4) VALUE "NONE".
01  WS-OUT PIC X(3) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-OUT REQUIRED.
01  S2.
    05  F1 LINE 1 COLUMN 1 PIC X(3) TO WS-OTHER.
    05  F2 LINE 2 COLUMN 1 PIC X(3) USING WS-IN REQUIRED.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    ACCEPT F1
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE WS-IN TO IN-1
    MOVE WS-OTHER TO OTHER-1
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-ACCEPT
    ACCEPT F2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY OF AN EMPTY FIELD " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT OF ANOTHER ITEM " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "OTHER ITEM=" OTHER-1 ". REQUIRED ITEM=" IN-1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CURSOR NEVER IN THE REQUIRED ITEM " R3 WS-OTHER "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT OF THE REQUIRED ITEM=" WS-IN "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
