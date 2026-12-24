*>--- conformance-case
*> id: 2002-GR-13_16_3_2-3
*> rules: [2002-GR-13.16.3.2-3, 2014-GR-13.18.3.2-3, GR-13.18.3.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_3_2-3.in
*> source-format: free
*>---
*> §2002:13.16.3.2 GR3: "The AUTO clause takes effect during the execution of an ACCEPT screen statement that
*> references the screen item for which the AUTO clause is specified." F1 has the AUTO clause and F2 has none. An
*> ACCEPT of F2 ends by the enter key after XYZ; an ACCEPT of F1 ends when its third character C is keyed; the next
*> ACCEPT of F2 takes DEF. A compiler that applies the clause to F2 ends the first ACCEPT at Z, and the enter key
*> then ends the second with an empty field; one that does not apply it to F1 leaves DEF in F1. The standard input
*> holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.3.2 GR3, §2023:13.18.3.3 GR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. AUTOREF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  WS-FIRST PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  F1 LINE 1 COLUMN 1 PIC X(3) TO WS-A AUTO.
    05  F2 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F2 END-ACCEPT
    MOVE WS-B TO WS-FIRST
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "WITHOUT AUTO=" WS-FIRST DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM OF THE AUTO CLAUSE=" WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AGAIN WITHOUT AUTO=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
