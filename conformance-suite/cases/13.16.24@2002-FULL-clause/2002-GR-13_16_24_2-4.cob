*>--- conformance-case
*> id: 2002-GR-13_16_24_2-4
*> rules: [2002-GR-13.16.24.2-4, 2014-GR-13.18.26.2-4, GR-13.18.26.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_24_2-4.in
*> source-format: free
*>---
*> §2002:13.16.24.2 GR4: "For fields that are both input and output, the FULL clause may be satisfied by the contents
*> of the literal or identifier referenced in the FROM or USING clause, as well as operator keyed data." An
*> alphanumeric item satisfies the clause when "either the entire item shall contain spaces, or both the first and last
*> character positions shall contain non-space characters" (§2002:13.16.24.2 GR3a). The enter key alone ends the ACCEPT
*> of an item that USING fills, of one that a FROM literal fills and of one that a FROM identifier fills. It does not
*> end the ACCEPT of an item whose USING content is a part of its size; ZZZ and the enter key do. A compiler that asks
*> for keyed data in every item puts ZZZ into the first one; one that asks for it in an item with a FROM clause puts it
*> there; one that ignores the clause leaves P in the last. The standard input holds the keys of the operator; a line
*> end is the enter key.
*> The later texts have the same rule: §2014:13.18.26.2 GR4, §2023:13.18.26.3 GR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. FULLUSE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "UVW".
01  WS-B PIC X(3) VALUE "???".
01  WS-SRC PIC X(3) VALUE "SRC".
01  WS-E PIC X(3) VALUE "???".
01  WS-C PIC X(3) VALUE "P".
01  WS-D PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  F1 LINE 1 COLUMN 1 PIC X(3) USING WS-A FULL.
    05  F2 LINE 2 COLUMN 1 PIC X(3) FROM "LIT" TO WS-B FULL.
    05  F5 LINE 5 COLUMN 1 PIC X(3) FROM WS-SRC TO WS-E FULL.
    05  F3 LINE 3 COLUMN 1 PIC X(3) USING WS-C FULL.
    05  F4 LINE 4 COLUMN 1 PIC X(3) TO WS-D.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    ACCEPT F5 END-ACCEPT
    ACCEPT F3 END-ACCEPT
    ACCEPT F4 END-ACCEPT
    IF WS-C (1:1) NOT = SPACE AND WS-C (3:1) NOT = SPACE
        MOVE "FULL" TO R1
    ELSE
        MOVE "PART" TO R1
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "USING=" WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM LITERAL=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM IDENTIFIER=" WS-E DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USING, A PART " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT=" WS-D DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
